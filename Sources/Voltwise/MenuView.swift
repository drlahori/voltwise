import AppKit
import Charts
import SwiftUI

/// The panel that drops down when you click the menu bar icon.
struct MenuView: View {
    @EnvironmentObject var monitor: BatteryMonitor
    @ObservedObject private var updater = Updater.shared
    @ObservedObject private var lowPower = LowPowerMode.shared
    @State private var hoverDate: Date?
    @ObservedObject private var usage = AppUsageMonitor.shared
    @AppStorage(Prefs.Key.colorIcon) private var colorIcon = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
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
            .font(.system(size: 14))
            .controlSize(.large)
        }
        .padding(18)
        .frame(width: 360)
    }

    // MARK: Header

    private func header(_ s: BatterySnapshot) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text("\(s.percent)%")
                .font(.system(size: 46, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(percentColor(s))
            VStack(alignment: .leading, spacing: 3) {
                Text(statusTitle(s)).font(.system(size: 16, weight: .bold))
                Text(statusDetail(s)).font(.system(size: 14)).foregroundStyle(.secondary)
                if lowPower.isOn {
                    Label("Low Power Mode on", systemImage: "leaf.fill")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.yellow)
                }
            }
        }
    }

    /// Matches the menu bar icon's colour when "Colour icon by battery level" is on.
    private func percentColor(_ s: BatterySnapshot) -> Color {
        if colorIcon { return Color(nsColor: MenuBarRenderer.color(forLevel: s.percent, pluggedIn: s.isPluggedIn)) }
        return s.percent <= Prefs.lowThreshold && !s.isPluggedIn ? Color.red : Color.primary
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
        // Three equal columns across the full width, each stat centred in a soft tile.
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            GridRow {
                stat("Health", s.healthPercent.map { String(format: "%.0f%%", $0) } ?? s.condition ?? "–")
                stat("Cycles", s.cycleCount.map(String.init) ?? "–")
                stat("Temp", s.temperatureC.map { String(format: "%.1f°C", $0) } ?? "–")
            }
            GridRow {
                stat(powerLabel(s), s.batteryWatts.flatMap { abs($0) >= 0.05 ? String(format: "%.1f W", abs($0)) : nil } ?? "–")
                stat("Adapter", s.adapterWatts.map { "\($0) W" } ?? "–")
                stat("Unplugged", Fmt.duration(monitor.timeOnBatteryToday))
                    .help("Total time on battery today")
            }
        }
    }

    private func powerLabel(_ s: BatterySnapshot) -> String {
        guard let w = s.batteryWatts, abs(w) >= 0.05 else { return s.isPluggedIn ? "Power in" : "Power use" }
        return w > 0 ? "Power in" : "Power use"
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(title).font(.system(size: 12)).foregroundStyle(.secondary)
                .lineLimit(1).minimumScaleFactor(0.8)
            Text(value).font(.system(size: 18, weight: .semibold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 10)   // keeps text off the tile edges
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 9).fill(Color.primary.opacity(0.06)))
    }

    // MARK: Update banner

    @ViewBuilder private var updateBanner: some View {
        switch updater.state {
        case .available:
            HStack {
                Image(systemName: "arrow.down.circle.fill").foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text("A new version is ready").font(.system(size: 14, weight: .semibold))
                    if let note = updater.whatsNew {
                        Text(note).font(.system(size: 12)).foregroundStyle(.secondary).lineLimit(2)
                    }
                }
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
        HStack(spacing: 6) {
            Image(systemName: "leaf.fill").font(.system(size: 14)).foregroundStyle(lowPower.isOn ? Color.yellow : Color.secondary)
            Text("Low Power Mode").font(.system(size: 14))
            Spacer()
            Toggle("Low Power Mode", isOn: Binding(get: { lowPower.isOn },
                                                   set: { on in DispatchQueue.main.async { lowPower.set(on) } }))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
        .help("Slows the Mac a little to make the battery last longer. macOS asks for your password to switch it.")
    }

    // MARK: Top apps

    private var topApps: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Using the most power").font(.system(size: 12)).foregroundStyle(.secondary)
            if usage.top.isEmpty {
                Text("No app is working hard right now.").font(.system(size: 12)).foregroundStyle(.tertiary)
            } else {
                ForEach(usage.top) { app in
                    HStack(spacing: 8) {
                        Image(nsImage: app.icon).resizable().frame(width: 22, height: 22)
                        Text(app.name).font(.system(size: 14)).lineLimit(1)
                        Spacer()
                        let tint = app.impact == "High" ? Color.red : app.impact == "Medium" ? Color.orange : Color.green
                        Text(app.impact)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(tint)
                            .padding(.horizontal, 7).padding(.vertical, 2)
                            .background(Capsule().fill(tint.opacity(0.15)))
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
            if let h = nearest(points, to: hoverDate, by: \.date) {
                // Hovering: show the time and level under the mouse instead of the title.
                Text("\(h.date.formatted(date: .omitted, time: .shortened)) · \(h.percent)% · \(h.pluggedIn ? "Plugged in" : "On battery")")
                    .font(.system(size: 12, weight: .medium)).monospacedDigit()
            } else {
                Text("Last 6 hours").font(.system(size: 12)).foregroundStyle(.secondary)
            }
            if points.count < 2 {
                Text("The chart fills in as Voltwise collects readings.")
                    .font(.caption).foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, minHeight: 60, alignment: .center)
            } else {
                Chart {
                    ForEach(points, id: \.date) { p in
                        AreaMark(x: .value("Time", p.date), y: .value("Battery", p.percent))
                            .foregroundStyle(Color.green.opacity(0.18))
                        LineMark(x: .value("Time", p.date), y: .value("Battery", p.percent))
                            .foregroundStyle(Color.green)
                    }
                    if let h = nearest(points, to: hoverDate, by: \.date) {
                        RuleMark(x: .value("Time", h.date)).foregroundStyle(Color.primary.opacity(0.35))
                        PointMark(x: .value("Time", h.date), y: .value("Battery", h.percent))
                            .foregroundStyle(Color.green).symbolSize(40)
                    }
                }
                .chartHover($hoverDate)
                .chartXScale(domain: cutoff...now)   // always show the full 6 hours
                .chartXAxis {
                    AxisMarks(values: hourMarks(from: cutoff, to: now)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.hour()).font(.system(size: 12))
                    }
                }
                .chartYScale(domain: 0...100)
                .chartYAxis { AxisMarks(values: [0, 50, 100]) { _ in AxisGridLine(); AxisValueLabel().font(.system(size: 11)) } }
                .frame(height: 80)
            }
        }
    }

    /// Every 2nd whole hour in the window, leaving out any too close to either edge
    /// (where the label would be cut off).
    private func hourMarks(from start: Date, to end: Date) -> [Date] {
        let cal = Calendar.current
        guard var t = cal.nextDate(after: start, matching: DateComponents(minute: 0), matchingPolicy: .nextTime)
        else { return [] }
        var marks: [Date] = []
        while t < end {
            if t.timeIntervalSince(start) > 30 * 60, end.timeIntervalSince(t) > 45 * 60,
               cal.component(.hour, from: t) % 2 == 0 { marks.append(t) }
            t = t.addingTimeInterval(3600)
        }
        return marks
    }

    // MARK: Recent sessions

    @ViewBuilder private var recentSessions: some View {
        let closed = Array(monitor.log.sessions.filter { !$0.isOpen }.suffix(3).reversed())
        if !closed.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Recent").font(.system(size: 12)).foregroundStyle(.secondary)
                ForEach(closed) { SessionRow(session: $0, compact: true) }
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
                    .font(compact ? .system(size: 14) : .body)
                Text(session.start.formatted(date: .abbreviated, time: .shortened))
                    .font(compact ? .system(size: 12) : .caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(session.startPercent)% → \(session.endPercent)%").monospacedDigit()
                    .font(compact ? .system(size: 14) : .body)
                if !compact, let r = session.percentPerHour {
                    Text(String(format: "%+.1f%%/h", r)).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}
