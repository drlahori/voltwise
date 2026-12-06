import AppKit
import SwiftUI

@main
struct VoltwiseApp: App {
    @StateObject private var monitor = BatteryMonitor()

    init() {
        // Start these at launch so they have data by the time the panel opens.
        Notifier.setUp()
        _ = AppUsageMonitor.shared
        _ = Updater.shared
        _ = LowPowerMode.shared
        LaunchAtLogin.setUpOnLaunch()
    }

    var body: some Scene {
        MenuBarExtra {
            MenuView().environmentObject(monitor)
        } label: {
            MenuBarLabel(monitor: monitor)
        }
        .menuBarExtraStyle(.window)
    }
}

/// The icon + text shown in the menu bar.
/// The whole item is drawn as one picture: the menu bar reliably shows a single image,
/// but drops custom-drawn images placed inside text.
struct MenuBarLabel: View {
    @ObservedObject var monitor: BatteryMonitor
    @AppStorage(Prefs.Key.showPercent) private var showPercent = true
    @AppStorage(Prefs.Key.showTime) private var showTime = false
    @AppStorage(Prefs.Key.menuIconStyle) private var style = MenuIconStyle.battery.rawValue
    @AppStorage(Prefs.Key.colorIcon) private var colorIcon = false
    @ObservedObject private var theme = ThemeWatcher.shared
    @ObservedObject private var lowPower = LowPowerMode.shared

    var body: some View {
        let s = monitor.current
        let time = showTime ? monitor.estimate.map { Fmt.minutes($0.minutes) } : nil
        Image(nsImage: MenuBarRenderer.image(style: MenuIconStyle(rawValue: style) ?? .battery,
                                             percent: s?.percent,
                                             pluggedIn: s?.isPluggedIn ?? false,
                                             showPercent: showPercent,
                                             timeText: time,
                                             colored: colorIcon,
                                             dark: theme.isDark,
                                             lowPower: lowPower.isOn))
    }
}

/// Tracks Light/Dark mode, so a coloured menu bar icon can draw its text white or black.
final class ThemeWatcher: ObservableObject {
    static let shared = ThemeWatcher()
    @Published private(set) var isDark = ThemeWatcher.readDark()

    private init() {
        DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("AppleInterfaceThemeChangedNotification"), object: nil, queue: .main
        ) { [weak self] _ in self?.isDark = ThemeWatcher.readDark() }
    }

    private static func readDark() -> Bool {
        UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"
    }
}

/// The menu bar icon styles the user can pick in Settings.
enum MenuIconStyle: String, CaseIterable, Identifiable {
    case battery, percentInside, gauge, symbol
    var id: String { rawValue }
    var title: String {
        switch self {
        case .battery: return "Battery (like macOS)"
        case .percentInside: return "Battery with % inside"
        case .gauge: return "Voltwise gauge"
        case .symbol: return "Simple symbol"
        }
    }
}

/// Draws the menu bar item as one "template" image, so macOS colours it
/// to match the menu bar (white on dark, black on light).
enum MenuBarRenderer {
    static let height: CGFloat = 18

    /// Colour for text and outlines. Black in plain (template) mode: macOS recolours it.
    private static var ink = NSColor.black
    /// Colour for the part that shows the level.
    private static var levelColor = NSColor.black

    /// `colored`: tint the level green / yellow / red. The image is then drawn in real
    /// colours (not a template), so text uses white or black to match Light/Dark mode.
    static func image(style: MenuIconStyle, percent: Int?, pluggedIn: Bool,
                      showPercent: Bool, timeText: String?,
                      colored: Bool = false, dark: Bool = false, lowPower: Bool = false) -> NSImage {
        let pct = max(0, min(100, percent ?? 0))
        ink = colored ? (dark ? NSColor.white : NSColor.black) : NSColor.black
        levelColor = colored ? color(forLevel: pct, pluggedIn: pluggedIn) : NSColor.black
        var parts: [String] = []
        if let t = timeText { parts.append(t) }
        if showPercent, percent != nil, style != .percentInside { parts.append("\(pct)%") }
        let text = parts.joined(separator: " · ")

        let font = NSFont.systemFont(ofSize: NSFont.systemFontSize)   // same size as menu bar text
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: ink]
        let textSize = text.isEmpty ? NSSize.zero : (text as NSString).size(withAttributes: attrs)
        let glyph = glyphSize(style, pluggedIn: pluggedIn)
        let gap: CGFloat = text.isEmpty ? 0 : 4
        // A leaf at the very start while Low Power Mode is on.
        let leaf = lowPower ? leafImage() : nil
        let leafWidth = leaf.map { $0.size.width + 3 } ?? 0
        let size = NSSize(width: leafWidth + ceil(textSize.width) + gap + glyph.width, height: height)

        let image = NSImage(size: size)
        let scale: CGFloat = 2   // sharp on Retina screens
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil,
                                         pixelsWide: Int(size.width * scale), pixelsHigh: Int(size.height * scale),
                                         bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                         colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
        else { return image }
        rep.size = size

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        if let leaf {
            let r = NSRect(x: 0, y: (height - leaf.size.height) / 2, width: leaf.size.width, height: leaf.size.height)
            leaf.draw(in: r)
            (colored ? NSColor.systemYellow : ink).set()
            r.fill(using: .sourceAtop)   // tint the leaf
        }
        if !text.isEmpty {
            (text as NSString).draw(at: NSPoint(x: leafWidth, y: (height - textSize.height) / 2), withAttributes: attrs)
        }
        let transform = NSAffineTransform()
        transform.translateX(by: size.width - glyph.width, yBy: (height - glyph.height) / 2)
        transform.concat()
        switch style {
        case .battery: drawBattery(level: CGFloat(pct) / 100, pluggedIn: pluggedIn)
        case .percentInside: drawPercentInside(pct, pluggedIn: pluggedIn)
        case .gauge: drawGauge(level: CGFloat(pct) / 100, pluggedIn: pluggedIn)
        case .symbol:
            symbolImage(pct, pluggedIn: pluggedIn)?.draw(in: NSRect(origin: .zero, size: glyph))
            (colored ? levelColor : ink).set()
            NSRect(origin: .zero, size: glyph).fill(using: .sourceAtop)   // tint the symbol
        }
        NSGraphicsContext.restoreGraphicsState()

        image.addRepresentation(rep)
        image.isTemplate = !colored
        return image
    }

    /// Green when healthy or charging, yellow under 50%, red at or below your low-battery alert level.
    static func color(forLevel pct: Int, pluggedIn: Bool) -> NSColor {
        if pluggedIn { return .systemGreen }
        if pct <= Prefs.lowThreshold { return .systemRed }
        if pct < 50 { return .systemYellow }
        return .systemGreen
    }

    private static func glyphSize(_ style: MenuIconStyle, pluggedIn: Bool) -> NSSize {
        switch style {
        case .battery: return NSSize(width: 27, height: 13)
        case .percentInside: return NSSize(width: pluggedIn ? 37 : 30, height: 13)
        case .gauge: return NSSize(width: 16, height: 16)
        case .symbol: return symbolImage(0, pluggedIn: pluggedIn)?.size ?? NSSize(width: 24, height: 12)
        }
    }

    // Battery outline + nub on the right.
    private static func drawOutline(width: CGFloat) {
        ink.withAlphaComponent(0.45).set()
        let body = NSBezierPath(roundedRect: NSRect(x: 0.6, y: 0.6, width: width, height: 11.8),
                                xRadius: 3.4, yRadius: 3.4)
        body.lineWidth = 1.2
        body.stroke()
        NSBezierPath(roundedRect: NSRect(x: width + 1.6, y: 4.5, width: 1.8, height: 4),
                     xRadius: 0.9, yRadius: 0.9).fill()
    }

    // macOS style: fills to the exact level, bolt while plugged in.
    private static func drawBattery(level: CGFloat, pluggedIn: Bool) {
        drawOutline(width: 23)
        let inner = NSRect(x: 2.4, y: 2.4, width: 19.4, height: 8.2)
        if level > 0 {
            levelColor.setFill()
            NSBezierPath(roundedRect: NSRect(x: inner.minX, y: inner.minY,
                                             width: max(2, inner.width * level), height: inner.height),
                         xRadius: 1.8, yRadius: 1.8).fill()
        }
        if pluggedIn { drawBolt(in: NSRect(x: 8, y: 2.2, width: 8, height: 8.6), cutGap: true) }
    }

    // Lightly filled battery with the number in the middle.
    private static func drawPercentInside(_ pct: Int, pluggedIn: Bool) {
        let x: CGFloat = pluggedIn ? 7 : 0
        if pluggedIn { drawBolt(in: NSRect(x: 0, y: 2, width: 5.5, height: 9), cutGap: false) }
        let t = NSAffineTransform(); t.translateX(by: x, yBy: 0); t.concat()
        drawOutline(width: 26)
        let inner = NSRect(x: 2.2, y: 2.2, width: 22.8, height: 8.6)
        (levelColor == ink ? ink.withAlphaComponent(0.3) : levelColor.withAlphaComponent(0.6)).setFill()
        NSBezierPath(roundedRect: NSRect(x: inner.minX, y: inner.minY,
                                         width: inner.width * CGFloat(pct) / 100, height: inner.height),
                     xRadius: 1.8, yRadius: 1.8).fill()
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.5, weight: .bold),
                                                    .foregroundColor: ink]
        let str = "\(pct)" as NSString
        let sz = str.size(withAttributes: attrs)
        str.draw(at: NSPoint(x: 0.6 + (26 - sz.width) / 2, y: 0.6 + (11.8 - sz.height) / 2), withAttributes: attrs)
    }

    // Ring gauge like the Voltwise logo.
    private static func drawGauge(level: CGFloat, pluggedIn: Bool) {
        let c = NSPoint(x: 8, y: 8), r: CGFloat = 6.0
        func arc(to fraction: CGFloat) -> NSBezierPath {
            let p = NSBezierPath()
            p.appendArc(withCenter: c, radius: r, startAngle: 225, endAngle: 225 - 270 * fraction, clockwise: true)
            p.lineWidth = 3.2   // thick enough to read at a glance
            p.lineCapStyle = .round
            return p
        }
        ink.withAlphaComponent(0.28).setStroke(); arc(to: 1).stroke()
        if level > 0 { levelColor.setStroke(); arc(to: level).stroke() }
        if pluggedIn { drawBolt(in: NSRect(x: 5.8, y: 4.7, width: 4.4, height: 6.6), cutGap: false) }
    }

    private static func leafImage() -> NSImage? {
        NSImage(systemSymbolName: "leaf.fill", accessibilityDescription: "Low Power Mode")?
            .withSymbolConfiguration(.init(pointSize: 11, weight: .semibold))
    }

    private static func symbolImage(_ pct: Int, pluggedIn: Bool) -> NSImage? {
        let name: String
        if pluggedIn { name = "battery.100percent.bolt" } else {
            switch pct {
            case ..<13: name = "battery.0percent"
            case ..<38: name = "battery.25percent"
            case ..<63: name = "battery.50percent"
            case ..<88: name = "battery.75percent"
            default: name = "battery.100percent"
            }
        }
        return NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 14, weight: .regular))
    }

    private static func drawBolt(in r: NSRect, cutGap: Bool) {
        let pts: [(CGFloat, CGFloat)] = [(0.62, 1), (0, 0.43), (0.42, 0.43), (0.3, 0), (0.95, 0.57), (0.53, 0.57)]
        let bolt = NSBezierPath()
        for (i, p) in pts.enumerated() {
            let pt = NSPoint(x: r.minX + p.0 * r.width, y: r.minY + p.1 * r.height)
            if i == 0 { bolt.move(to: pt) } else { bolt.line(to: pt) }
        }
        bolt.close()
        if cutGap {   // clear a thin gap so the bolt stands out from the fill
            NSGraphicsContext.current?.compositingOperation = .destinationOut
            bolt.lineWidth = 2
            bolt.lineJoinStyle = .round
            NSColor.black.setStroke()
            bolt.stroke()
            NSGraphicsContext.current?.compositingOperation = .sourceOver
        }
        ink.setFill()
        bolt.fill()
    }
}

/// Opens (or brings forward) the dashboard window.
enum DashboardWindow {
    private static var window: NSWindow?

    static func show(monitor: BatteryMonitor) {
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 780, height: 560),
                             styleMask: [.titled, .closable, .miniaturizable],   // fixed size
                             backing: .buffered, defer: false)
            w.title = "Voltwise"
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: DashboardView().environmentObject(monitor))
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
