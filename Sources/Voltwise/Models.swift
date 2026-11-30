import Foundation

/// A point on the battery-level chart (saved every couple of minutes).
struct Sample: Codable {
    var date: Date
    var percent: Int
    var pluggedIn: Bool
    var charging: Bool
    var watts: Double?
    var tempC: Double?
}

/// A continuous stretch of time either on battery or plugged in.
struct Session: Codable, Identifiable {
    enum Kind: String, Codable { case onBattery, pluggedIn }

    var id = UUID()
    var kind: Kind
    var start: Date
    var end: Date
    var startPercent: Int
    var endPercent: Int
    var energyWh: Double = 0          // energy used (on battery) or added (plugged in)
    var sleepSeconds: TimeInterval = 0
    var isOpen = false                // true while this is the current session

    var duration: TimeInterval { end.timeIntervalSince(start) }
    var awakeDuration: TimeInterval { max(0, duration - sleepSeconds) }
    var percentChange: Int { endPercent - startPercent }

    /// Average % per hour (negative = draining), ignoring time asleep.
    var percentPerHour: Double? {
        let hours = awakeDuration / 3600
        guard hours > 0.05 else { return nil }
        return Double(percentChange) / hours
    }
}

/// One battery-health reading per day, for the long-term trend.
struct HealthRecord: Codable {
    var date: Date
    var healthPercent: Double
    var cycleCount: Int?
    var maxCapacity: Int?
}

struct LogData: Codable {
    var samples: [Sample] = []
    var sessions: [Session] = []
    var health: [HealthRecord] = []
    var capacityTest: CapacityTest?
}

/// Saves the log as JSON in ~/Library/Application Support/Voltwise/log.json
enum LogStore {
    static var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Voltwise", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("log.json")
    }

    static func load() -> LogData {
        guard let raw = try? Data(contentsOf: fileURL),
              let data = try? JSONDecoder().decode(LogData.self, from: raw)
        else { return LogData() }
        return data
    }

    static func save(_ data: LogData) {
        guard let raw = try? JSONEncoder().encode(data) else { return }
        try? raw.write(to: fileURL, options: .atomic)
    }

    static func prune(_ data: inout LogData) {
        let cutoff = Date().addingTimeInterval(-Prefs.historyDays * 86_400)
        data.samples.removeAll { $0.date < cutoff }
        if data.sessions.count > 2_000 { data.sessions.removeFirst(data.sessions.count - 2_000) }
    }

    static func sessionsCSV(_ sessions: [Session]) -> String {
        let iso = ISO8601DateFormatter()
        var out = "type,start,end,duration_min,awake_min,start_percent,end_percent,percent_per_hour,energy_wh\n"
        for s in sessions {
            let rate = s.percentPerHour.map { String(format: "%.1f", $0) } ?? ""
            out += [
                s.kind == .onBattery ? "on_battery" : "plugged_in",
                iso.string(from: s.start), iso.string(from: s.end),
                String(Int(s.duration / 60)), String(Int(s.awakeDuration / 60)),
                String(s.startPercent), String(s.endPercent), rate,
                String(format: "%.2f", s.energyWh),
            ].joined(separator: ",") + "\n"
        }
        return out
    }
}

/// User preferences (shared with @AppStorage in the settings screen).
enum Prefs {
    enum Key {
        static let showPercent = "showPercent"
        static let showTime = "showTime"
        static let lowAlert = "lowAlert"
        static let lowThreshold = "lowThreshold"
        static let limitAlert = "limitAlert"
        static let chargeLimit = "chargeLimit"
        static let fullAlert = "fullAlert"
        static let tempAlert = "tempAlert"
        static let tempThreshold = "tempThreshold"
        static let sleepDrainAlert = "sleepDrainAlert"
        static let historyDays = "historyDays"
        static let menuIconStyle = "menuIconStyle"
        static let colorIcon = "colorIcon"
        static let notificationsOn = "notificationsOn"
        static let lowPowerAlert = "lowPowerAlert"
        static let updateAlert = "updateAlert"
    }

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            Key.showPercent: true,
            Key.showTime: false,
            Key.lowAlert: true,
            Key.lowThreshold: 20,
            Key.limitAlert: true,
            Key.chargeLimit: 80,
            Key.fullAlert: false,
            Key.tempAlert: true,
            Key.tempThreshold: 40,
            Key.sleepDrainAlert: true,
            Key.historyDays: 30,
            Key.menuIconStyle: "battery",
            Key.colorIcon: false,
            Key.notificationsOn: true,
            Key.lowPowerAlert: true,
            Key.updateAlert: true,
        ])
    }

    private static var d: UserDefaults { .standard }
    static var lowAlert: Bool { d.bool(forKey: Key.lowAlert) }
    static var lowThreshold: Int { d.integer(forKey: Key.lowThreshold) }
    static var limitAlert: Bool { d.bool(forKey: Key.limitAlert) }
    static var chargeLimit: Int { d.integer(forKey: Key.chargeLimit) }
    static var fullAlert: Bool { d.bool(forKey: Key.fullAlert) }
    static var tempAlert: Bool { d.bool(forKey: Key.tempAlert) }
    static var tempThreshold: Double { d.double(forKey: Key.tempThreshold) }
    static var sleepDrainAlert: Bool { d.bool(forKey: Key.sleepDrainAlert) }
    static var notificationsOn: Bool { d.bool(forKey: Key.notificationsOn) }
    static var lowPowerAlert: Bool { d.bool(forKey: Key.lowPowerAlert) }
    static var updateAlert: Bool { d.bool(forKey: Key.updateAlert) }
    static var historyDays: Double { max(1, d.double(forKey: Key.historyDays)) }
}

enum Fmt {
    static func duration(_ seconds: TimeInterval) -> String {
        let m = max(0, Int(seconds / 60))
        if m < 60 { return "\(m)m" }
        return "\(m / 60)h \(m % 60)m"
    }
    static func minutes(_ m: Int) -> String { duration(TimeInterval(m * 60)) }
}
