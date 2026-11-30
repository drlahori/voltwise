import AppKit
import Charts
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers

struct DashboardView: View {
    var body: some View {
        TabView {
            HistoryTab().tabItem { Label("History", systemImage: "chart.xyaxis.line") }
            SessionsTab().tabItem { Label("Sessions", systemImage: "list.bullet") }
            HealthTab().tabItem { Label("Health", systemImage: "heart") }
            BatteryCheckTab().tabItem { Label("Battery Check", systemImage: "checkmark.seal") }
            SettingsTab().tabItem { Label("Settings", systemImage: "gear") }
        }
        .padding()
        .frame(minWidth: 680, minHeight: 480)
    }
}

// MARK: - History

struct HistoryTab: View {
    @EnvironmentObject var monitor: BatteryMonitor
    @State private var hours = 24

    var body: some View {
        let now = Date()
        let cutoff = now.addingTimeInterval(-Double(hours) * 3600)
        let points = monitor.log.samples.filter { $0.date > cutoff }
        let sessions = monitor.log.sessions.filter { $0.end > cutoff }
        let unplugged = sessions.filter { $0.kind == .onBattery && $0.awakeDuration > 10 * 60 }

        VStack(alignment: .leading, spacing: 16) {
            Picker("Range", selection: $hours) {
                Text("24 hours").tag(24)
                Text("7 days").tag(24 * 7)
                Text("30 days").tag(24 * 30)
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 320)

            HStack(spacing: 24) {
                summary("Typical drain", monitor.typicalDrainRate.map { String(format: "%.1f%%/h", -$0) } ?? "–")
                summary("Full charge lasts", monitor.typicalDrainRate.map { Fmt.minutes(Int(100 / -$0 * 60)) } ?? "–")
                summary("Avg. time unplugged", unplugged.isEmpty ? "–"
                        : Fmt.duration(unplugged.reduce(0) { $0 + $1.duration } / Double(unplugged.count)))
                summary("Longest unplugged", unplugged.map(\.duration).max().map(Fmt.duration) ?? "–")
                summary("Charges", String(sessions.filter { $0.kind == .pluggedIn }.count))
            }

            if points.count < 2 {
                ContentUnavailable(text: "Not enough data yet. Keep Voltwise running and check back soon.")
            } else {
                Chart(points, id: \.date) { p in
                    LineMark(x: .value("Time", p.date), y: .value("Battery %", p.percent),
                             series: .value("Series", "level"))
                        .foregroundStyle(Color.secondary.opacity(0.5))
                        .interpolationMethod(.monotone)
                    PointMark(x: .value("Time", p.date), y: .value("Battery %", p.percent))
                        .foregroundStyle(by: .value("State", p.pluggedIn ? "Plugged in" : "On battery"))
                        .symbolSize(14)
                }
                .chartForegroundStyleScale(["On battery": Color.orange, "Plugged in": Color.green])
                .chartXScale(domain: cutoff...now)   // always show the whole chosen range
                .chartYScale(domain: 0...100)
                .frame(minHeight: 260)
            }
            Spacer(minLength: 0)
        }
    }

    private func summary(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.weight(.semibold)).monospacedDigit()
        }
    }
}

// MARK: - Sessions

struct SessionsTab: View {
    @EnvironmentObject var monitor: BatteryMonitor
    @State private var filter = 0

    var body: some View {
        let all = monitor.log.sessions.reversed().filter {
            filter == 0 || (filter == 1 ? $0.kind == .onBattery : $0.kind == .pluggedIn)
        }
        VStack(alignment: .leading) {
            HStack {
                Picker("Show", selection: $filter) {
                    Text("All").tag(0)
                    Text("On battery").tag(1)
                    Text("Charging").tag(2)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 300)
                Spacer()
                Button("Export CSV…") { exportCSV() }
            }
            if all.isEmpty {
                ContentUnavailable(text: "Sessions appear here each time you plug in or unplug.")
            } else {
                List(all) { s in
                    HStack {
                        SessionRow(session: s)
                        if s.energyWh > 0.1 {
                            Text(String(format: "%.1f Wh", s.energyWh))
                                .font(.caption).foregroundStyle(.secondary)
                                .frame(width: 60, alignment: .trailing)
                        }
                        if s.isOpen { Text("Now").font(.caption.bold()).foregroundStyle(Color.accentColor) }
                    }
                }
            }
        }
    }

    private func exportCSV() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "battery-sessions.csv"
        panel.allowedContentTypes = [.commaSeparatedText]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? LogStore.sessionsCSV(monitor.log.sessions).write(to: url, atomically: true, encoding: .utf8)
    }
}

// MARK: - Health

struct HealthTab: View {
    @EnvironmentObject var monitor: BatteryMonitor

    var body: some View {
        let s = monitor.current
        VStack(alignment: .leading, spacing: 16) {
            Grid(alignment: .leading, horizontalSpacing: 32, verticalSpacing: 10) {
                GridRow {
                    row("Health", s?.healthPercent.map { String(format: "%.1f%%", $0) } ?? "–")
                    row("Condition", s?.condition ?? "–")
                }
                GridRow {
                    row("Charge cycles", s?.cycleCount.map(String.init) ?? "–")
                    row("Temperature", s?.temperatureC.map { String(format: "%.1f°C", $0) } ?? "–")
                }
                GridRow {
                    row("Capacity now", s?.maxCapacity.map { "\($0) mAh" } ?? "–")
                    row("Capacity when new", s?.designCapacity.map { "\($0) mAh" } ?? "–")
                }
                GridRow {
                    row("Voltage", s?.voltage.map { String(format: "%.2f V", $0) } ?? "–")
                    row("Charger", s?.adapterName ?? s?.adapterWatts.map { "\($0) W" } ?? "Not connected")
                }
            }

            Text(advice(s)).font(.callout).foregroundStyle(.secondary)

            Text("Health over time").font(.headline)
            if monitor.log.health.count < 2 {
                ContentUnavailable(text: "Voltwise records health once a day. The trend appears after a few days.")
            } else {
                Chart(monitor.log.health, id: \.date) { r in
                    LineMark(x: .value("Date", r.date), y: .value("Health %", r.healthPercent))
                    PointMark(x: .value("Date", r.date), y: .value("Health %", r.healthPercent))
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .frame(minHeight: 180)
            }
            Spacer(minLength: 0)
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.body.weight(.medium)).monospacedDigit()
        }
    }

    private func advice(_ s: BatterySnapshot?) -> String {
        guard let h = s?.healthPercent else { return "" }
        switch h {
        case 90...: return "Your battery is in great shape."
        case 80..<90: return "Normal wear. Using a charge limit and avoiding heat will slow it down."
        default: return "Your battery has noticeably aged. Apple usually considers under 80% a candidate for service."
        }
    }
}

// MARK: - Settings

struct SettingsTab: View {
    @EnvironmentObject var monitor: BatteryMonitor
    @AppStorage(Prefs.Key.showPercent) private var showPercent = true
    @AppStorage(Prefs.Key.showTime) private var showTime = false
    @AppStorage(Prefs.Key.lowAlert) private var lowAlert = true
    @AppStorage(Prefs.Key.lowThreshold) private var lowThreshold = 20
    @AppStorage(Prefs.Key.limitAlert) private var limitAlert = true
    @AppStorage(Prefs.Key.chargeLimit) private var chargeLimit = 80
    @AppStorage(Prefs.Key.fullAlert) private var fullAlert = false
    @AppStorage(Prefs.Key.tempAlert) private var tempAlert = true
    @AppStorage(Prefs.Key.tempThreshold) private var tempThreshold = 40.0
    @AppStorage(Prefs.Key.sleepDrainAlert) private var sleepDrainAlert = true
    @AppStorage(Prefs.Key.historyDays) private var historyDays = 30.0
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var confirmClear = false

    var body: some View {
        Form {
            Section("Menu bar") {
                Toggle("Show percentage", isOn: $showPercent)
                Toggle("Show time remaining", isOn: $showTime)
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { on in
                        if on { try? SMAppService.mainApp.register() } else { try? SMAppService.mainApp.unregister() }
                    }
            }
            Section("Smart alerts") {
                Toggle("Low battery", isOn: $lowAlert)
                Stepper("Warn at \(lowThreshold)%", value: $lowThreshold, in: 5...50, step: 5).disabled(!lowAlert)
                Toggle("Remind me to unplug (protects battery health)", isOn: $limitAlert)
                Stepper("Unplug reminder at \(chargeLimit)%", value: $chargeLimit, in: 50...95, step: 5).disabled(!limitAlert)
                Toggle("Fully charged", isOn: $fullAlert)
                Toggle("Battery too hot", isOn: $tempAlert)
                Stepper("Hot above \(Int(tempThreshold))°C", value: $tempThreshold, in: 30...50, step: 1).disabled(!tempAlert)
                Toggle("Unusual drain while asleep", isOn: $sleepDrainAlert)
            }
            Section("History") {
                Stepper("Keep chart data for \(Int(historyDays)) days", value: $historyDays, in: 7...365, step: 7)
                Button("Clear all history…", role: .destructive) { confirmClear = true }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog("Delete all battery history?", isPresented: $confirmClear) {
            Button("Delete", role: .destructive) { monitor.clearHistory() }
        }
    }
}

/// Simple empty-state text (ContentUnavailableView needs macOS 14).
struct ContentUnavailable: View {
    let text: String
    var body: some View {
        Text(text)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, minHeight: 120)
            .multilineTextAlignment(.center)
    }
}
