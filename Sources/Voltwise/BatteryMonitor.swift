import AppKit
import Combine
import Foundation
import IOKit.ps

/// Watches the battery, keeps the log, and computes smart estimates.
final class BatteryMonitor: ObservableObject {
    struct Estimate {
        var minutes: Int
        var target: Int?      // e.g. 80 when charging to the charge limit
        var source: String    // where the number came from, shown to the user
    }

    @Published private(set) var current: BatterySnapshot?
    @Published var log: LogData
    @Published private(set) var estimate: Estimate?

    private var timer: Timer?
    private var lastEnergyDate: Date?
    private var lastSampleDate = Date.distantPast
    private var recent: [(date: Date, level: Double)] = []   // high-res readings for rate maths
    private var sleepStart: (date: Date, percent: Int)?
    let notifier = Notifier()
    var capacityTestLastDate: Date?

    init() {
        Prefs.registerDefaults()
        log = LogStore.load()
        // Sessions left open when the app last quit are closed where they stopped,
        // except the latest one if the app was only closed for a few minutes:
        // that one carries on (refresh() closes it if the power state changed).
        let resumable = log.sessions.lastIndex { $0.isOpen && Date().timeIntervalSince($0.end) < 10 * 60 }
        for i in log.sessions.indices where i != resumable { log.sessions[i].isOpen = false }
        // Drop very short sessions (e.g. from quickly reopening the app).
        log.sessions.removeAll { !$0.isOpen && $0.duration < 60 }
        notifier.requestAuthorization()
        refresh()
        startObserving()
    }

    // MARK: - Observing

    private func startObserving() {
        // macOS calls this whenever the power source changes (plug/unplug, % change).
        let context = Unmanaged.passUnretained(self).toOpaque()
        if let source = IOPSNotificationCreateRunLoopSource({ ctx in
            guard let ctx else { return }
            Unmanaged<BatteryMonitor>.fromOpaque(ctx).takeUnretainedValue().refresh()
        }, context)?.takeRetainedValue() {
            CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode)
        }

        // Watts and temperature change constantly, so also poll every 30 s.
        timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in self?.refresh() }

        let ws = NSWorkspace.shared.notificationCenter
        ws.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self, let s = self.current else { return }
            self.sleepStart = (Date(), s.percent)
            LogStore.save(self.log)
        }
        ws.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.handleWake()
        }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            LogStore.save(self.log)
        }
    }

    func refresh() {
        guard let snap = BatteryReader.read() else { current = nil; return }
        let previous = current
        current = snap

        if previous?.isPluggedIn != snap.isPluggedIn { recent.removeAll() }
        recent.append((snap.date, snap.precisePercent))
        recent.removeAll { snap.date.timeIntervalSince($0.date) > 30 * 60 }

        updateSession(with: snap)
        recordSample(snap)
        recordHealth(snap)
        updateCapacityTest(snap)
        estimate = computeEstimate(snap)
        notifier.evaluate(snap, previous: previous, estimate: estimate)
    }

    private func handleWake() {
        defer { sleepStart = nil }
        recent.removeAll()   // the rate across a sleep gap would be meaningless
        guard let start = sleepStart, let now = BatteryReader.read() else { refresh(); return }
        let slept = Date().timeIntervalSince(start.date)
        if !now.isPluggedIn, let i = openSessionIndex, log.sessions[i].kind == .onBattery {
            log.sessions[i].sleepSeconds += slept
        }
        let lost = start.percent - now.percent
        if !now.isPluggedIn, Prefs.sleepDrainAlert, lost >= 5, slept > 15 * 60 {
            notifier.send(
                id: "sleepDrain",
                title: "Battery drained while asleep",
                body: "Lost \(lost)% in \(Fmt.duration(slept)) of sleep. An app or connected device may be keeping your Mac awake."
            )
        }
        lastEnergyDate = nil
        refresh()
    }

    // MARK: - Logging

    private var openSessionIndex: Int? { log.sessions.lastIndex { $0.isOpen } }

    /// The session currently in progress (on battery or plugged in).
    var currentSession: Session? { openSessionIndex.map { log.sessions[$0] } }

    private func updateSession(with s: BatterySnapshot) {
        let kind: Session.Kind = s.isPluggedIn ? .pluggedIn : .onBattery
        let now = s.date

        if let i = openSessionIndex, log.sessions[i].kind == kind {
            if let last = lastEnergyDate, let w = s.batteryWatts {
                let dt = now.timeIntervalSince(last)
                if dt < 300 { log.sessions[i].energyWh += abs(w) * dt / 3600 }   // skip sleep gaps
            }
            log.sessions[i].end = now
            log.sessions[i].endPercent = s.percent
        } else {
            if let i = openSessionIndex {
                log.sessions[i].isOpen = false
                log.sessions[i].end = now
                if log.sessions[i].duration < 60 { log.sessions.remove(at: i) }   // ignore quick blips
            }
            log.sessions.append(Session(kind: kind, start: now, end: now,
                                        startPercent: s.percent, endPercent: s.percent, isOpen: true))
            LogStore.save(log)
        }
        lastEnergyDate = now
    }

    private func recordSample(_ s: BatterySnapshot) {
        guard s.date.timeIntervalSince(lastSampleDate) >= 120 else { return }
        lastSampleDate = s.date
        log.samples.append(Sample(date: s.date, percent: s.percent, pluggedIn: s.isPluggedIn,
                                  charging: s.isCharging, watts: s.batteryWatts, tempC: s.temperatureC))
        LogStore.prune(&log)
        LogStore.save(log)
    }

    private func recordHealth(_ s: BatterySnapshot) {
        guard let h = s.healthPercent else { return }
        if let last = log.health.last, Calendar.current.isDate(last.date, inSameDayAs: s.date) { return }
        log.health.append(HealthRecord(date: s.date, healthPercent: h, cycleCount: s.cycleCount, maxCapacity: s.maxCapacity))
    }

    // MARK: - Smart estimates

    /// % per hour over the last ~30 minutes of readings (negative = draining).
    private func recentRate() -> Double? {
        guard let first = recent.first, let last = recent.last else { return nil }
        let hours = last.date.timeIntervalSince(first.date) / 3600
        guard hours >= 5.0 / 60 else { return nil }   // need at least 5 minutes of data
        return (last.level - first.level) / hours
    }

    /// Your typical drain rate, from on-battery sessions in the last two weeks.
    var typicalDrainRate: Double? {
        let cutoff = Date().addingTimeInterval(-14 * 86_400)
        let past = log.sessions.filter { $0.kind == .onBattery && !$0.isOpen && $0.start > cutoff && $0.awakeDuration > 20 * 60 }
        let hours = past.reduce(0) { $0 + $1.awakeDuration / 3600 }
        let drop = past.reduce(0) { $0 + $1.percentChange }
        guard hours > 0.5, drop < 0 else { return nil }
        return Double(drop) / hours
    }

    private func computeEstimate(_ s: BatterySnapshot) -> Estimate? {
        if !s.isPluggedIn {
            if let rate = recentRate(), rate < -0.5 {
                return Estimate(minutes: Int(s.precisePercent / -rate * 60), target: nil, source: "at your current usage")
            }
            if let t = s.systemTimeToEmpty {
                return Estimate(minutes: t, target: nil, source: "macOS estimate")
            }
            // Right after waking, there's no recent data yet: use this trip so far.
            if let session = currentSession, session.kind == .onBattery,
               session.awakeDuration > 10 * 60, session.percentChange <= -1,
               let rate = session.percentPerHour, rate < -0.5 {
                return Estimate(minutes: Int(s.precisePercent / -rate * 60), target: nil, source: "based on this session")
            }
            if let rate = typicalDrainRate {
                return Estimate(minutes: Int(s.precisePercent / -rate * 60), target: nil, source: "based on your usual usage")
            }
            return nil
        }

        guard s.isCharging else { return nil }
        let limit = Prefs.limitAlert ? Prefs.chargeLimit : 100
        let target = s.percent < limit ? limit : 100
        if let rate = recentRate(), rate > 1 {
            let mins = (Double(target) - s.precisePercent) / rate * 60
            // Charging slows down near the top, so pad estimates that go past 80%.
            let padded = target > 80 ? mins * 1.25 : mins
            return Estimate(minutes: max(1, Int(padded)), target: target, source: "at the current charging speed")
        }
        if target == 100, let t = s.systemTimeToFull {
            return Estimate(minutes: t, target: 100, source: "macOS estimate")
        }
        return nil
    }

    // MARK: - Stats for the UI

    /// Total time spent on battery since midnight.
    var timeOnBatteryToday: TimeInterval {
        let midnight = Calendar.current.startOfDay(for: Date())
        return log.sessions
            .filter { $0.kind == .onBattery && $0.end > midnight }
            .reduce(0) { $0 + $1.end.timeIntervalSince(max($1.start, midnight)) }
    }

    func clearHistory() {
        log = LogData()
        LogStore.save(log)
        refresh()
    }
}
