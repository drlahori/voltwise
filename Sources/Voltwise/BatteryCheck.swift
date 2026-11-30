import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Quick check

enum Verdict: String {
    case likeNew = "Like new"
    case good = "Good"
    case worn = "Worn"
    case service = "Service recommended"

    var color: Color {
        switch self {
        case .likeNew, .good: return .green
        case .worn: return .orange
        case .service: return .red
        }
    }

    var explanation: String {
        switch self {
        case .likeNew: return "This battery holds its full rated charge and has barely been used. That's what you'd expect from a new Mac."
        case .good: return "This battery has normal wear and still holds most of its original charge."
        case .worn: return "This battery has aged noticeably. It works, but a full charge won't last as long as when it was new."
        case .service: return "This battery holds under 80% of its original charge, or macOS has flagged it. Apple usually recommends a replacement at this point."
        }
    }
}

/// An instant verdict built from what the battery reports about itself.
struct QuickCheck {
    struct Item: Identifiable {
        let id = UUID()
        let label: String
        let hint: String
        let value: String
        let ok: Bool?          // nil = can't tell right now
    }

    let verdict: Verdict
    let items: [Item]
    let snapshot: BatterySnapshot

    init?(_ snapshot: BatterySnapshot?) {
        guard let s = snapshot else { return nil }
        self.snapshot = s
        let health = s.healthPercent
        let cycles = s.cycleCount
        let condition = s.condition ?? ""
        let flagged = condition.lowercased().contains("service") || condition.lowercased().contains("check")

        if flagged || (health ?? 100) < 80 {
            verdict = .service
        } else if (health ?? 100) < 85 {
            verdict = .worn
        } else if let h = health, h >= 98, (cycles ?? 0) < 10 {
            verdict = .likeNew
        } else {
            verdict = .good
        }

        var list: [Item] = []
        list.append(Item(label: "Charge cycles", hint: "New batteries have fewer than 10. Mac batteries are rated for 1000.",
                         value: cycles.map(String.init) ?? "–", ok: cycles.map { $0 < 1000 }))
        list.append(Item(label: "Health", hint: "Capacity compared to when new",
                         value: health.map { String(format: "%.1f%%", $0) } ?? "–", ok: health.map { $0 >= 80 }))
        list.append(Item(label: "Condition", hint: "As reported by macOS",
                         value: condition.isEmpty ? "–" : condition, ok: condition.isEmpty ? nil : !flagged))
        list.append(Item(label: "Temperature", hint: "Under 40°C is healthy",
                         value: s.temperatureC.map { String(format: "%.1f°C", $0) } ?? "–", ok: s.temperatureC.map { $0 < 40 }))
        if s.isPluggedIn {
            let works = s.isCharging || s.isFullyCharged || s.percent >= 95 || (s.batteryWatts ?? 0) > 0.5
            list.append(Item(label: "Charging", hint: "Accepts power from the charger",
                             value: works ? "Works" : "Not charging", ok: works ? true : nil))
        } else {
            list.append(Item(label: "Charging", hint: "Plug in the charger to check", value: "–", ok: nil))
        }
        items = list
    }
}

// MARK: - Capacity test

/// Measures real capacity: charge to 100%, then add up the energy actually drawn while
/// the battery runs down. Time asleep and time plugged in are left out of the maths.
struct CapacityTest: Codable {
    enum Phase: String, Codable { case chargingToFull, readyToUnplug, running, paused, finished }

    static let stopPercent = 10.0

    var phase: Phase = .chargingToFull
    var created = Date()
    var startedAt: Date?
    var finishedAt: Date?
    var startPercent: Double = 100
    var lastPercent: Double = 100
    var energyWh: Double = 0
    var voltageSum: Double = 0
    var voltageCount: Int = 0
    var designMah: Int?

    /// Percentage points actually used while measuring.
    var usedPercent: Double { max(0, startPercent - lastPercent) }

    /// Energy a full 0–100% battery would deliver, extrapolated from what was measured.
    var projectedWh: Double? { usedPercent >= 5 ? energyWh / usedPercent * 100 : nil }

    var averageVoltage: Double? { voltageCount > 0 ? voltageSum / Double(voltageCount) : nil }

    /// Rated energy: the design capacity (mAh) at the average voltage seen during the test.
    var ratedWh: Double? {
        guard let mah = designMah, let v = averageVoltage else { return nil }
        return Double(mah) * v / 1000
    }

    var percentOfRated: Double? {
        guard let p = projectedWh, let r = ratedWh, r > 0 else { return nil }
        return p / r * 100
    }

    var progress: Double {
        let span = startPercent - Self.stopPercent
        guard span > 0 else { return 0 }
        return min(1, max(0, usedPercent / span))
    }
}

extension BatteryMonitor {
    func startCapacityTest() {
        log.capacityTest = CapacityTest(designMah: current?.designCapacity)
        capacityTestLastDate = nil
        LogStore.save(log)
        refresh()
    }

    func cancelCapacityTest() {
        log.capacityTest = nil
        LogStore.save(log)
    }

    /// Called on every reading.
    func updateCapacityTest(_ s: BatterySnapshot) {
        guard var t = log.capacityTest else { return }
        let before = t.phase

        switch t.phase {
        case .chargingToFull:
            if s.isPluggedIn && (s.isFullyCharged || s.percent >= 100) { t.phase = .readyToUnplug }

        case .readyToUnplug:
            if !s.isPluggedIn {
                t.phase = .running
                t.startedAt = s.date
                t.startPercent = s.precisePercent
                t.lastPercent = s.precisePercent
                capacityTestLastDate = s.date
            }

        case .running:
            if s.isPluggedIn {
                t.phase = .paused
                capacityTestLastDate = nil
                break
            }
            let gap = capacityTestLastDate.map { s.date.timeIntervalSince($0) } ?? .infinity
            if gap < 300, let w = s.batteryWatts {
                t.energyWh += abs(w) * gap / 3600
            } else {
                // A gap (sleep, app restart): we didn't measure the energy, so leave
                // that stretch of charge out of the calculation too.
                t.startPercent += s.precisePercent - t.lastPercent
            }
            if let v = s.voltage { t.voltageSum += v; t.voltageCount += 1 }
            if t.designMah == nil { t.designMah = s.designCapacity }
            t.lastPercent = s.precisePercent
            capacityTestLastDate = s.date
            if s.precisePercent <= CapacityTest.stopPercent {
                t.phase = .finished
                t.finishedAt = s.date
            }

        case .paused:
            if !s.isPluggedIn {
                // Charge added while plugged in doesn't count as capacity.
                t.startPercent += s.precisePercent - t.lastPercent
                t.lastPercent = s.precisePercent
                t.phase = .running
                capacityTestLastDate = s.date
            }

        case .finished:
            break
        }

        log.capacityTest = t
        if t.phase != before {
            LogStore.save(log)
            if t.phase == .finished {
                let result = t.percentOfRated.map { String(format: " Your battery delivers %.0f%% of its rated capacity.", $0) } ?? ""
                notifier.send(id: "capacityTest", title: "Capacity test finished",
                              body: "Plug in your Mac now.\(result) See the full result in Battery Check.")
            }
        }
    }
}

// MARK: - Report

enum BatteryReport {
    static var modelIdentifier: String {
        var size = 0
        sysctlbyname("hw.model", nil, &size, nil, 0)
        guard size > 0 else { return "Unknown" }
        var buffer = [CChar](repeating: 0, count: size)
        sysctlbyname("hw.model", &buffer, &size, nil, 0)
        return String(cString: buffer)
    }

    static func rows(check: QuickCheck, test: CapacityTest?) -> [(String, String)] {
        let s = check.snapshot
        var rows: [(String, String)] = [
            ("Verdict", check.verdict.rawValue),
            ("Charge cycles", s.cycleCount.map(String.init) ?? "–"),
            ("Health", s.healthPercent.map { String(format: "%.1f%%", $0) } ?? "–"),
            ("Capacity now", s.maxCapacity.map { "\($0) mAh" } ?? "–"),
            ("Rated capacity", s.designCapacity.map { "\($0) mAh" } ?? "–"),
            ("Condition", s.condition ?? "–"),
            ("Temperature", s.temperatureC.map { String(format: "%.1f°C", $0) } ?? "–"),
        ]
        if let t = test, t.phase == .finished, let wh = t.projectedWh {
            let pct = t.percentOfRated.map { String(format: " (%.1f%% of rated)", $0) } ?? ""
            rows.append(("Measured capacity (test)", String(format: "%.1f Wh", wh) + pct))
        }
        rows.append(("Mac model", modelIdentifier))
        rows.append(("macOS", ProcessInfo.processInfo.operatingSystemVersionString))
        return rows
    }

    static func summaryText(check: QuickCheck, test: CapacityTest?) -> String {
        var out = "Voltwise Battery Report — \(Date().formatted(date: .long, time: .shortened))\n"
        for (k, v) in rows(check: check, test: test) { out += "\(k): \(v)\n" }
        return out
    }

    @MainActor
    static func savePDF(check: QuickCheck, test: CapacityTest?) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Voltwise Battery Report.pdf"
        panel.allowedContentTypes = [.pdf]
        guard panel.runModal() == .OK, let url = panel.url else { return }

        let page = ReportPage(check: check, test: test).frame(width: 595)   // A4 width in points
        let renderer = ImageRenderer(content: page)
        renderer.render { size, draw in
            var box = CGRect(origin: .zero, size: size)
            guard let ctx = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            ctx.beginPDFPage(nil)
            draw(ctx)
            ctx.endPDFPage()
            ctx.closePDF()
        }
    }

    static func copySummary(check: QuickCheck, test: CapacityTest?) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(summaryText(check: check, test: test), forType: .string)
    }
}

/// The printable one-page report.
struct ReportPage: View {
    let check: QuickCheck
    let test: CapacityTest?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Battery Report").font(.system(size: 22, weight: .bold))
                    Text(Date().formatted(date: .long, time: .shortened)).font(.system(size: 11))
                        .foregroundColor(Color(white: 0.35))
                }
                Spacer()
                Text(check.verdict.rawValue)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(check.verdict.color)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(check.verdict.color.opacity(0.12), in: Capsule())
            }
            Divider()
            ForEach(Array(BatteryReport.rows(check: check, test: test).enumerated()), id: \.offset) { pair in
                let row = pair.element
                HStack {
                    Text(row.0).foregroundColor(Color(white: 0.35))
                    Spacer()
                    Text(row.1).fontWeight(.semibold)
                }
                .font(.system(size: 12))
            }
            Divider()
            Text("Readings come from the battery's own management chip. The capacity test result is measured by Voltwise.")
                .font(.system(size: 9))
                .foregroundColor(Color(white: 0.35))
        }
        .padding(40)
        .foregroundColor(.black)
        .background(Color.white)
    }
}

// MARK: - Screen

struct BatteryCheckTab: View {
    @EnvironmentObject var monitor: BatteryMonitor
    @State private var section = 0
    @State private var forward = true

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            AnimatedSegments(segments: [Segment(value: 0, title: "Quick check"),
                                        Segment(value: 1, title: "Capacity test"),
                                        Segment(value: 2, title: "Report")],
                             selection: Binding(get: { section }, set: { new in
                                 forward = new > section
                                 section = new
                             }))

            if let check = QuickCheck(monitor.current) {
                ZStack(alignment: .topLeading) {
                    Group {
                        switch section {
                        case 0: quick(check)
                        case 1: capacityTest
                        default: report(check)
                        }
                    }
                    .id(section)
                    .transition(.pageSlide(forward: forward))
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .clipped()
            } else {
                ContentUnavailable(text: "No battery found on this Mac.")
            }
            Spacer(minLength: 0)
        }
    }

    // Quick check

    private func quick(_ check: QuickCheck) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                Image(systemName: check.verdict == .service ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(check.verdict.color)
                VStack(alignment: .leading, spacing: 4) {
                    Text("VERDICT").font(.caption.weight(.semibold)).foregroundStyle(check.verdict.color)
                    Text(check.verdict.rawValue).font(.title.weight(.bold))
                    Text(check.verdict.explanation).foregroundStyle(.secondary)
                }
            }
            HStack(alignment: .top, spacing: 16) {
                capacityBars(check.snapshot)
                VStack(spacing: 0) {
                    ForEach(check.items) { item in
                        HStack(spacing: 10) {
                            Image(systemName: item.ok == nil ? "minus.circle" : (item.ok! ? "checkmark.circle.fill" : "xmark.circle.fill"))
                                .foregroundStyle(item.ok == nil ? Color.secondary : (item.ok! ? Color.green : Color.red))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(item.label)
                                Text(item.hint).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(item.value).fontWeight(.semibold).monospacedDigit()
                        }
                        .padding(.vertical, 6)
                        Divider()
                    }
                }
                .frame(maxWidth: .infinity)
            }
            HStack {
                Spacer()
                Button("Run full capacity test") { section = 1 }
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    private func capacityBars(_ s: BatterySnapshot) -> some View {
        let now = Double(s.maxCapacity ?? 0)
        let rated = Double(s.designCapacity ?? 0)
        let top = max(now, rated, 1)
        return VStack(alignment: .leading, spacing: 10) {
            Text("Capacity").font(.headline)
            bar("Holds now", value: s.maxCapacity.map { "\($0) mAh" } ?? "–", fraction: now / top, color: .green)
            bar("Rated (when new)", value: s.designCapacity.map { "\($0) mAh" } ?? "–", fraction: rated / top, color: .gray)
            if let h = s.healthPercent {
                Text(String(format: "%.1f%% health", h)).font(.title2.weight(.bold)).foregroundStyle(.green)
                if h > 100 {
                    Text("New batteries often read slightly above 100%. That's normal.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: 280, alignment: .leading)
    }

    private func bar(_ title: String, value: String, fraction: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack { Text(title).foregroundStyle(.secondary); Spacer(); Text(value).fontWeight(.semibold) }
                .font(.callout)
            ProgressView(value: min(1, max(0, fraction))).tint(color)
        }
    }

    // Capacity test

    @ViewBuilder
    private var capacityTest: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Full capacity test").font(.title2.weight(.bold))
            Text("Measures how much energy the battery really delivers, rather than trusting its own report. Takes a few hours. Use your Mac normally while it runs. Sleep is fine: time asleep is left out.")
                .foregroundStyle(.secondary)

            if let t = monitor.log.capacityTest {
                steps(t)
                testStatus(t)
                HStack {
                    Spacer()
                    if t.phase == .finished {
                        Button("Run again") { monitor.startCapacityTest() }
                        Button("See report") { section = 2 }.buttonStyle(.borderedProminent)
                    } else {
                        Button("Cancel test", role: .destructive) { monitor.cancelCapacityTest() }
                    }
                }
            } else {
                Button("Start capacity test") { monitor.startCapacityTest() }
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    private func steps(_ t: CapacityTest) -> some View {
        let index: Int
        switch t.phase {
        case .chargingToFull: index = 0
        case .readyToUnplug, .running, .paused: index = 1
        case .finished: index = 3
        }
        let titles = ["1. Charge to 100%", "2. Unplug and use it until 10%", "3. See the result"]
        return HStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { i in
                HStack(spacing: 8) {
                    Image(systemName: i < index ? "checkmark.circle.fill" : (i == index ? "largecircle.fill.circle" : "circle"))
                        .foregroundStyle(i < index ? Color.green : (i == index ? Color.accentColor : Color.secondary))
                    Text(titles[i]).fontWeight(i == index ? .semibold : .regular)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    @ViewBuilder
    private func testStatus(_ t: CapacityTest) -> some View {
        switch t.phase {
        case .chargingToFull:
            Text("Plug in and let it charge to 100%. If macOS holds the charge at 80%, open the battery menu and choose \"Charge to Full Now\".")
        case .readyToUnplug:
            Text("Fully charged. Unplug whenever you're ready, then use your Mac normally.").fontWeight(.semibold)
        case .paused:
            Text("Paused because the charger is connected. Unplug to continue.").foregroundStyle(.orange)
        case .running, .finished:
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(t.phase == .finished ? "Finished" : String(format: "In progress: %.0f%% → %.0f%%", t.startPercent, t.lastPercent))
                        .fontWeight(.semibold)
                    Spacer()
                    Text(String(format: "%.0f%% of the test done", t.progress * 100)).foregroundStyle(.secondary)
                }
                ProgressView(value: t.progress)
                HStack(spacing: 30) {
                    metric("Energy measured", String(format: "%.1f Wh", t.energyWh))
                    metric(t.phase == .finished ? "Real full capacity" : "Projected full capacity",
                           t.projectedWh.map { String(format: "%.1f Wh", $0) } ?? "Measuring…")
                    metric(t.ratedWh.map { String(format: "Compared to rated %.1f Wh", $0) } ?? "Compared to rated",
                           t.percentOfRated.map { String(format: "%.1f%%", $0) } ?? "–")
                }
            }
        }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.weight(.semibold)).monospacedDigit()
        }
    }

    // Report

    private func report(_ check: QuickCheck) -> some View {
        HStack(alignment: .top, spacing: 24) {
            ScrollView {
                ReportPage(check: check, test: monitor.log.capacityTest)
                    .frame(width: 420)
                    .shadow(color: .black.opacity(0.15), radius: 8, y: 3)
                    .padding(8)
            }
            .frame(width: 440)
            VStack(alignment: .leading, spacing: 12) {
                Text("Share the result").font(.title2.weight(.bold))
                Text("Useful when buying or selling a Mac, checking a new purchase, or keeping a record for warranty claims.")
                    .foregroundStyle(.secondary)
                Button("Save as PDF…") { BatteryReport.savePDF(check: check, test: monitor.log.capacityTest) }
                    .buttonStyle(.borderedProminent)
                Button("Copy summary as text") { BatteryReport.copySummary(check: check, test: monitor.log.capacityTest) }
            }
        }
    }
}
