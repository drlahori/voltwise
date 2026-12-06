import AppKit
import Charts
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

enum DashTab: Int, CaseIterable {
    case history, sessions, health, check, settings

    var title: String {
        switch self {
        case .history: return "History"
        case .sessions: return "Sessions"
        case .health: return "Health"
        case .check: return "Battery Check"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .history: return "chart.xyaxis.line"
        case .sessions: return "list.bullet"
        case .health: return "heart"
        case .check: return "checkmark.seal"
        case .settings: return "gear"
        }
    }
}

struct DashboardView: View {
    @State private var tab: DashTab = .history
    @State private var forward = true   // which way the pages slide

    var body: some View {
        VStack(spacing: 16) {
            AnimatedSegments(
                segments: DashTab.allCases.map { Segment(value: $0, title: $0.title, icon: $0.icon) },
                selection: Binding(get: { tab }, set: { new in
                    forward = new.rawValue > tab.rawValue
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { tab = new }
                })
            )

            ZStack {
                page(tab)
                    .id(tab)
                    .transition(.pageSlide(forward: forward))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .clipped()
        }
        .padding()
        .frame(width: 780, height: 560)   // fixed size; matches the window in VoltwiseApp.swift
    }

    @ViewBuilder private func page(_ tab: DashTab) -> some View {
        switch tab {
        case .history: HistoryTab()
        case .sessions: SessionsTab()
        case .health: HealthTab()
        case .check: BatteryCheckTab()
        case .settings: SettingsTab()
        }
    }
}

// MARK: - History

struct HistoryTab: View {
    @EnvironmentObject var monitor: BatteryMonitor
    @State private var hours = 24
    @State private var hoverDate: Date?

    var body: some View {
        let now = Date()
        let cutoff = now.addingTimeInterval(-Double(hours) * 3600)
        let points = monitor.log.samples.filter { $0.date > cutoff }
        let sessions = monitor.log.sessions.filter { $0.end > cutoff }
        let unplugged = sessions.filter { $0.kind == .onBattery && $0.awakeDuration > 10 * 60 }

        VStack(alignment: .leading, spacing: 16) {
            AnimatedSegments(segments: [Segment(value: 24, title: "24 hours"),
                                        Segment(value: 24 * 7, title: "7 days"),
                                        Segment(value: 24 * 30, title: "30 days")],
                             selection: $hours)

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
                Chart {
                    ForEach(points, id: \.date) { p in
                        LineMark(x: .value("Time", p.date), y: .value("Battery %", p.percent),
                                 series: .value("Series", "level"))
                            .foregroundStyle(Color.secondary.opacity(0.5))
                            .interpolationMethod(.monotone)
                        PointMark(x: .value("Time", p.date), y: .value("Battery %", p.percent))
                            .foregroundStyle(by: .value("State", p.pluggedIn ? "Plugged in" : "On battery"))
                            .symbolSize(14)
                    }
                    if let h = nearest(points, to: hoverDate, by: \.date) {
                        RuleMark(x: .value("Time", h.date)).foregroundStyle(Color.primary.opacity(0.3))
                        PointMark(x: .value("Time", h.date), y: .value("Battery %", h.percent))
                            .foregroundStyle(Color.primary).symbolSize(70)
                            .annotation(position: h.percent > 60 ? .bottom : .top,
                                        alignment: h.date.timeIntervalSince(cutoff) > now.timeIntervalSince(cutoff) * 0.75
                                            ? .trailing : .leading) {
                                HoverBubble(title: h.date.formatted(date: .abbreviated, time: .shortened),
                                            value: "\(h.percent)%",
                                            detail: [h.pluggedIn ? "Plugged in" : "On battery",
                                                     h.watts.map { String(format: "%.1f W", abs($0)) }]
                                                .compactMap { $0 }.joined(separator: " · "))
                            }
                    }
                }
                .chartHover($hoverDate)
                .chartForegroundStyleScale(["On battery": Color.orange, "Plugged in": Color.green])
                .animation(.easeInOut(duration: 0.35), value: hours)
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
    @State private var hoverDate: Date?

    var body: some View {
        let s = monitor.current
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                summaryCard(s)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                    tile("Charge cycles", s?.cycleCount.map(String.init) ?? "–",
                         s?.cycleCount.map { "\($0) of ~1000 rated" })
                    tile("Temperature", s?.temperatureC.map { String(format: "%.1f°C", $0) } ?? "–",
                         s?.temperatureC.map { $0 < 35 ? "Normal" : $0 < 40 ? "Warm" : "Hot" })
                    tile("Voltage", s?.voltage.map { String(format: "%.2f V", $0) } ?? "–", nil)
                    tile("Charger", s?.adapterName ?? s?.adapterWatts.map { "\($0) W" } ?? "Not connected", nil)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Health over time").font(.headline)
                    if monitor.log.health.count < 2 {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar").foregroundStyle(.secondary)
                            Text(todayText(s)).foregroundStyle(.secondary)
                        }
                        .font(.callout)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.primary.opacity(0.05)))
                    } else {
                        let recs = monitor.log.health
                        Chart {
                            ForEach(recs, id: \.date) { r in
                                LineMark(x: .value("Date", r.date), y: .value("Health %", r.healthPercent))
                                PointMark(x: .value("Date", r.date), y: .value("Health %", r.healthPercent))
                            }
                            if let h = nearest(recs, to: hoverDate, by: \.date) {
                                RuleMark(x: .value("Date", h.date)).foregroundStyle(Color.primary.opacity(0.3))
                                PointMark(x: .value("Date", h.date), y: .value("Health %", h.healthPercent))
                                    .foregroundStyle(Color.primary).symbolSize(70)
                                    .annotation(position: .bottom,
                                                alignment: h.date > recs[recs.count * 3 / 4].date ? .trailing : .leading) {
                                        HoverBubble(title: h.date.formatted(date: .abbreviated, time: .omitted),
                                                    value: String(format: "%.1f%% health", h.healthPercent),
                                                    detail: [h.maxCapacity.map { "\($0) mAh" },
                                                             h.cycleCount.map { "\($0) cycles" }]
                                                        .compactMap { $0 }.joined(separator: " · "))
                                    }
                            }
                        }
                        .chartHover($hoverDate)
                        .chartYScale(domain: .automatic(includesZero: false))
                        .frame(minHeight: 180)
                    }
                }
            }
            .padding(.top, 4)
        }
    }

    // Big health number, condition, and a bar showing capacity now vs when new.
    private func summaryCard(_ s: BatterySnapshot?) -> some View {
        let health = s?.healthPercent
        let nowText = s?.maxCapacity.map { "Now: \($0) mAh" } ?? "Now: –"
        let newText = s?.designCapacity.map { "When new: \($0) mAh" } ?? "When new: –"
        return HStack(alignment: .center, spacing: 24) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Health").font(.caption).foregroundStyle(.secondary)
                Text(health.map { String(format: "%.1f%%", $0) } ?? "–")
                    .font(.system(size: 40, weight: .semibold, design: .rounded)).monospacedDigit()
                Text(s?.condition ?? "–")
                    .font(.callout.weight(.medium))
                    .foregroundStyle(color(health))
            }
            .frame(minWidth: 150, alignment: .leading)

            VStack(alignment: .leading, spacing: 8) {
                Text(advice(s)).font(.callout)
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.primary.opacity(0.1))
                        Capsule().fill(color(health))
                            .frame(width: g.size.width * CGFloat((health ?? 0) / 100))
                    }
                }
                .frame(height: 10)
                HStack {
                    Text(nowText)
                    Spacer()
                    Text(newText)
                }
                .font(.caption).foregroundStyle(.secondary).monospacedDigit()
            }
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.primary.opacity(0.05)))
    }

    private func tile(_ title: String, _ value: String, _ note: String?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.weight(.semibold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(note ?? " ").font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.primary.opacity(0.05)))
    }

    private func color(_ health: Double?) -> Color {
        guard let h = health else { return .secondary }
        return h >= 90 ? .green : h >= 80 ? .yellow : .orange
    }

    private func todayText(_ s: BatterySnapshot?) -> String {
        let today = s?.healthPercent.map { String(format: "Today: %.1f%%. ", $0) } ?? ""
        return today + "Voltwise saves one reading a day, so the trend line appears after a few days."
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
    @AppStorage(Prefs.Key.menuIconStyle) private var iconStyle = MenuIconStyle.battery.rawValue
    @AppStorage(Prefs.Key.colorIcon) private var colorIcon = false
    @AppStorage(Prefs.Key.notificationsOn) private var notificationsOn = true
    @AppStorage(Prefs.Key.lowPowerAlert) private var lowPowerAlert = true
    @AppStorage(Prefs.Key.updateAlert) private var updateAlert = true
    @State private var macBlocksNotifications = false
    @ObservedObject private var updater = Updater.shared
    @AppStorage(Prefs.Key.lowAlert) private var lowAlert = true
    @AppStorage(Prefs.Key.lowThreshold) private var lowThreshold = 20
    @AppStorage(Prefs.Key.limitAlert) private var limitAlert = true
    @AppStorage(Prefs.Key.chargeLimit) private var chargeLimit = 80
    @AppStorage(Prefs.Key.fullAlert) private var fullAlert = false
    @AppStorage(Prefs.Key.tempAlert) private var tempAlert = true
    @AppStorage(Prefs.Key.tempThreshold) private var tempThreshold = 40.0
    @AppStorage(Prefs.Key.sleepDrainAlert) private var sleepDrainAlert = true
    @AppStorage(Prefs.Key.historyDays) private var historyDays = 30.0
    @State private var launchAtLogin = LaunchAtLogin.isOn || LaunchAtLogin.needsApproval
    @State private var loginNeedsApproval = LaunchAtLogin.needsApproval
    @ObservedObject private var lowPower = LowPowerMode.shared
    @State private var confirmClear = false

    private func legend(_ color: Color, _ name: String, _ meaning: String) -> some View {
        HStack(spacing: 10) {
            Circle().fill(color).frame(width: 12, height: 12).frame(width: 14)
            Text(name).fontWeight(.semibold).frame(width: 56, alignment: .leading)
            Text(meaning).foregroundStyle(.secondary)
        }
    }

    private func checkPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async { macBlocksNotifications = settings.authorizationStatus == .denied }
        }
    }

    private var updateText: String {
        if !updater.canUpdate { return "Updates work when Voltwise is built with build-app.sh." }
        switch updater.state {
        case .checking: return "Checking…"
        case .upToDate: return "Voltwise is up to date."
        case .available: return "A new version is ready."
        case .updating: return "Updating… Voltwise will reopen by itself."
        case .failed(let m): return m
        case .unknown: return "Couldn't check right now (no internet?)."
        }
    }

    var body: some View {
        Form {
            Section("Menu bar") {
                Picker("Icon style", selection: $iconStyle) {
                    ForEach(MenuIconStyle.allCases) { style in
                        HStack {
                            Image(nsImage: MenuBarRenderer.image(style: style, percent: 75, pluggedIn: false,
                                                                 showPercent: false, timeText: nil))
                            Text(style.title)
                        }
                        .tag(style.rawValue)
                    }
                }
                Toggle(isOn: $colorIcon) {
                    Text("Colour icon by battery level")
                    Text("The icon's colour shows how much charge is left at a glance.")
                }
                if colorIcon {
                    legend(.green, "Green", "50% or more, or charging")
                    legend(.yellow, "Yellow", "Below 50%")
                    legend(.red, "Red", "At or below your low-battery level (\(lowThreshold)%)")
                }
                HStack(spacing: 10) {
                    Image(systemName: "leaf.fill").foregroundStyle(Color.yellow).frame(width: 14)
                    Text("A leaf appears while Low Power Mode is on.").foregroundStyle(.secondary)
                }
                Toggle("Show percentage", isOn: $showPercent)
                Toggle("Show time remaining", isOn: $showTime)
            }
            Section("Startup") {
                Toggle(isOn: $launchAtLogin) {
                    Text("Open Voltwise when I log in")
                    Text("Voltwise starts by itself after you restart your Mac.")
                }
                .onChange(of: launchAtLogin) { on in
                    LaunchAtLogin.remember(on)
                    loginNeedsApproval = LaunchAtLogin.needsApproval
                }
                if loginNeedsApproval {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
                        Text("macOS needs you to allow Voltwise in Login Items.").foregroundStyle(.secondary)
                        Spacer()
                        Button("Open Settings") { LaunchAtLogin.openSettings() }
                    }
                }
            }
            Section("Low Power Mode") {
                Toggle(isOn: Binding(get: { lowPower.noPasswordSetUp },
                                     set: { on in if on { lowPower.allowWithoutPassword() } else { lowPower.removeNoPasswordRule() } })) {
                    Text("Switch without asking for my password")
                    Text("macOS asks for your password one last time. After that Voltwise may only turn Low Power Mode on or off, nothing else.")
                }
            }
            Section("Updates") {
                HStack {
                    Text(updateText)
                    Spacer()
                    if updater.state == .available {
                        Button("Update now") { updater.update() }
                    } else {
                        Button("Check now") { updater.check() }
                            .disabled(!updater.canUpdate || updater.state == .checking || updater.state == .updating)
                    }
                }
            }
            Section("Notifications") {
                Toggle(isOn: $notificationsOn) {
                    Text("Allow Voltwise notifications")
                    Text("Turn off to silence all of them. You can also pick them one by one below.")
                }
                if notificationsOn && macBlocksNotifications {
                    HStack {
                        Label("macOS is blocking Voltwise's notifications.", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.orange)
                        Spacer()
                        Button("Open Settings") {
                            if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
                                NSWorkspace.shared.open(url)
                            }
                        }
                    }
                }
            }
            Section("Notify me when…") {
                Toggle("Low battery", isOn: $lowAlert)
                Stepper("Warn at \(lowThreshold)%", value: $lowThreshold, in: 5...50, step: 5).disabled(!lowAlert)
                Toggle("Remind me to unplug (protects battery health)", isOn: $limitAlert)
                Stepper("Unplug reminder at \(chargeLimit)%", value: $chargeLimit, in: 50...95, step: 5).disabled(!limitAlert)
                Toggle("Fully charged", isOn: $fullAlert)
                Toggle("Battery too hot", isOn: $tempAlert)
                Stepper("Hot above \(Int(tempThreshold))°C", value: $tempThreshold, in: 30...50, step: 1).disabled(!tempAlert)
                Toggle("Unusual drain while asleep", isOn: $sleepDrainAlert)
                Toggle("Low Power Mode turns on or off", isOn: $lowPowerAlert)
                Toggle("A Voltwise update is ready", isOn: $updateAlert)
            }
            .disabled(!notificationsOn)
            Section("History") {
                Stepper("Keep chart data for \(Int(historyDays)) days", value: $historyDays, in: 7...365, step: 7)
                Button("Clear all history…", role: .destructive) { confirmClear = true }
            }
        }
        .formStyle(.grouped)
        .onAppear(perform: checkPermission)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in checkPermission() }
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
