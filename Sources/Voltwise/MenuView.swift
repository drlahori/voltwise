import AppKit
import Charts
import SwiftUI

/// The panel that drops down when you click the menu bar icon.
struct MenuView: View {
    @EnvironmentObject var monitor: BatteryMonitor
    @ObservedObject private var updater = Updater.shared
    @ObservedObject private var lowPower = LowPowerMode.shared
    @ObservedObject private var usage = AppUsageMonitor.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            updateBanner
            if let s = monitor.current {
                header(s)
                statsGrid(s)
                lowPowerRow
                levelChart
                topApps
                recentSessions
            } else {
                Text("No battery found").font(.headline)
                Text("This Mac doesn't seem to have a battery.").foregroundStyle(.secondary)
            }
            Divider()
            HStack {
                Button("Open Dashboard…") { DashboardWindow.show(monitor: monitor) }
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
            }
        }
        .padding(16)
        .frame(width: 330)
    }

    // MARK: Header

    private func header(_ s: BatterySnapshot) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text("\(s.percent)%")
                .font(.system(size: 38, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(s.percent <= Prefs.lowThreshold && !s.isPluggedIn ? Color.red : Color.primary)
            VStack(alignment: .leading, spacing: 3) {
                Text(statusTitle(s)).font(.headline)
                Text(statusDetail(s)).font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private func statusTitle(_ s: BatterySnapshot) -> String {
        if !s.isPluggedIn { return "On battery" }
        if s.isCharging { return "Charging" }
        return s.isFullyCharged || s.percent >= 100 ? "Fully charged" : "Plugged in, not charging"
    }

    private func statusDetail(_ s: BatterySnapshot) -> String {
        var parts: [String] = []
        if let e = monitor.estimate {
            if let target = e.target {
                parts.append("~\(Fmt.minutes(e.minutes)) to \(target)%")
            } else {
                parts.append("~\(Fmt.minutes(e.minutes)) left")
            }
        } else if s.isPluggedIn ? s.isCharging : true {
            parts.append("Estimating…")
        }
        if let session = monitor.currentSession {
            parts.append(s.isPluggedIn ? "plugged in \(Fmt.duration(session.duration))"
                                       : "unplugged \(Fmt.duration(session.duration))")
        }
        return parts.joined(separator: " · ")
    }

    // MARK: Stats

    private func statsGrid(_ s: BatterySnapshot) -> some View {
        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
            GridRow {
                stat("Health", s.healthPercent.map { String(format: "%.0f%%", $0) } ?? s.condition ?? "–")
                stat("Cycles", s.cycleCount.map(String.init) ?? "–")
                stat("Temp", s.temperatureC.map { String(format: "%.1f°C", $0) } ?? "–")
            }
            GridRow {
                stat(powerLabel(s), s.batteryWatts.map { String(format: "%.1f W", abs($0)) } ?? "–")
                stat("Adapter", s.adapterWatts.map { "\($0) W" } ?? "–")
                stat("Today unplugged", Fmt.duration(monitor.timeOnBatteryToday))
            }
        }
    }

    private func powerLabel(_ s: BatterySnapshot) -> String {
        guard let w = s.batteryWatts else { return "Power" }
        return w >= 0 ? "Power in" : "Power use"
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.callout.weight(.medium)).monospacedDigit()
        }
    }

    // MARK: Update banner

    @ViewBuilder private var updateBanner: some View {
        switch updater.state {
        case .available:
            HStack {
                Image(systemName: "arrow.down.circle.fill").foregroundStyle(Color.accentColor)
                Text("A new version is ready").font(.callout)
                Spacer()
                Button("Update") { updater.update() }.controlSize(.small)
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color.accentColor.opacity(0.12)))
        case .updating:
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Updating… Voltwise will close and reopen in about a minute.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        case .failed(let message):
            Text(message).font(.caption).foregroundStyle(.red)
        default:
            EmptyView()
        }
    }

    // MARK: Low Power Mode

    private var lowPowerRow: some View {
        Toggle(isOn: Binding(get: { lowPower.isOn }, set: { on in DispatchQueue.main.async { lowPower.set(on) } })) {
            HStack(spacing: 6) {
                Image(systemName: "leaf.fill").foregroundStyle(lowPower.isOn ? Color.yellow : Color.secondary)
                Text("Low Power Mode").font(.callout)
            }
        }
        .toggleStyle(.switch)
        .controlSize(.small)
        .help("Slows the Mac a little to make the battery last longer. macOS asks for your password to switch it.")
    }

    // MARK: Top apps

    private var topApps: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Using the most power").font(.caption).foregroundStyle(.secondary)
            if usage.top.isEmpty {
                Text("No app is working hard right now.").font(.caption).foregroundStyle(.tertiary)
            } else {
                ForEach(usage.top) { app in
                    HStack(spacing: 8) {
                        Image(nsImage: app.icon).resizable().frame(width: 18, height: 18)
                        Text(app.name).font(.callout).lineLimit(1)
                        Spacer()
                        Text(app.impact)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(app.impact == "High" ? Color.red : app.impact == "Medium" ? Color.orange : Color.secondary)
                    }
                }
            }
        }
    }

    // MARK: Chart

    private var levelChart: some View {
        let now = Date()
        let cutoff = now.addingTimeInterval(-6 * 3600)
        let points = monitor.log.samples.filter { $0.date > cutoff }
        return VStack(alignment: .leading, spacing: 4) {
            Text("Last 6 hours").font(.caption).foregroundStyle(.secondary)
            if points.count < 2 {
                Text("The chart fills in as Voltwise collects readings.")
                    .font(.caption).foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, minHeight: 60, alignment: .center)
            } else {
                Chart(points, id: \.date) { p in
                    AreaMark(x: .value("Time", p.date), y: .value("Battery", p.percent))
                        .foregroundStyle(Color.green.opacity(0.18))
                    LineMark(x: .value("Time", p.date), y: .value("Battery", p.percent))
                        .foregroundStyle(Color.green)
                }
                .chartXScale(domain: cutoff...now)   // always show the full 6 hours
                .chartXAxis {
                    AxisMarks(values: .stride(by: .hour, count: 2)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.hour())
                    }
                }
                .chartYScale(domain: 0...100)
                .chartYAxis { AxisMarks(values: [0, 50, 100]) }
                .frame(height: 70)
            }
        }
    }

    // MARK: Recent sessions

    private var recentSessions: some View {
        let closed = monitor.log.sessions.filter { !$0.isOpen }.suffix(3).reversed()
        return VStack(alignment: .leading, spacing: 4) {
            if !closed.isEmpty {
                Text("Recent").font(.caption).foregroundStyle(.secondary)
                ForEach(Array(closed)) { SessionRow(session: $0, compact: true) }
            }
        }
    }
}

struct SessionRow: View {
    let session: Session
    var compact = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: session.kind == .onBattery ? "battery.50percent" : "bolt.fill")
                .foregroundStyle(session.kind == .onBattery ? Color.orange : Color.green)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 0) {
                Text(session.kind == .onBattery ? "On battery \(Fmt.duration(session.duration))"
                                                : "Charged \(Fmt.duration(session.duration))")
                    .font(compact ? .callout : .body)
                Text(session.start.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(session.startPercent)% → \(session.endPercent)%").monospacedDigit()
                    .font(compact ? .callout : .body)
                if !compact, let r = session.percentPerHour {
                    Text(String(format: "%+.1f%%/h", r)).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}
