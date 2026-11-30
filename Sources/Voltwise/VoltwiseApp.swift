import AppKit
import SwiftUI

@main
struct VoltwiseApp: App {
    @StateObject private var monitor = BatteryMonitor()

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
struct MenuBarLabel: View {
    @ObservedObject var monitor: BatteryMonitor
    @AppStorage(Prefs.Key.showPercent) private var showPercent = true
    @AppStorage(Prefs.Key.showTime) private var showTime = false

    var body: some View {
        // Like the Mac's own battery item: "51%" then a battery that fills to the exact level.
        // A single Text renders most reliably inside a menu bar label.
        Text("\(prefix)\(Image(nsImage: BatteryIcon.make(percent: monitor.current?.percent ?? 0,
                                                        pluggedIn: monitor.current?.isPluggedIn ?? false)))")
    }

    private var prefix: String {
        guard let s = monitor.current else { return "" }
        var parts: [String] = []
        if showTime, let e = monitor.estimate { parts.append(Fmt.minutes(e.minutes)) }
        if showPercent { parts.append("\(s.percent)%") }
        return parts.isEmpty ? "" : parts.joined(separator: " · ") + " "
    }
}

/// Draws the menu bar battery: outline, fill to the exact %, and a bolt when plugged in.
/// It's a "template" image, so macOS colours it to match the menu bar (light or dark).
enum BatteryIcon {
    static func make(percent: Int, pluggedIn: Bool) -> NSImage {
        let size = NSSize(width: 27, height: 13)
        let image = NSImage(size: size, flipped: false) { _ in
            let body = NSRect(x: 0.75, y: 0.75, width: 23.5, height: 11.5)
            let outline = NSBezierPath(roundedRect: body, xRadius: 3.5, yRadius: 3.5)
            outline.lineWidth = 1.2
            NSColor.black.withAlphaComponent(0.45).setStroke()
            outline.stroke()

            // The little terminal nub on the right.
            NSColor.black.withAlphaComponent(0.45).setFill()
            NSBezierPath(roundedRect: NSRect(x: 25, y: 4.5, width: 1.6, height: 4),
                         xRadius: 0.8, yRadius: 0.8).fill()

            // Fill to the exact level.
            let inner = body.insetBy(dx: 1.8, dy: 1.8)
            let level = CGFloat(max(0, min(100, percent))) / 100
            if level > 0 {
                NSColor.black.setFill()
                NSBezierPath(roundedRect: NSRect(x: inner.minX, y: inner.minY,
                                                 width: max(2, inner.width * level), height: inner.height),
                             xRadius: 2, yRadius: 2).fill()
            }

            // Bolt cut out of the middle while plugged in.
            if pluggedIn {
                let bolt = NSBezierPath()
                bolt.move(to: NSPoint(x: 13.4, y: 10.6))
                bolt.line(to: NSPoint(x: 8.6, y: 5.8))
                bolt.line(to: NSPoint(x: 12.0, y: 5.8))
                bolt.line(to: NSPoint(x: 10.8, y: 2.4))
                bolt.line(to: NSPoint(x: 15.6, y: 7.2))
                bolt.line(to: NSPoint(x: 12.2, y: 7.2))
                bolt.close()
                // Clear a thin gap around the bolt, then draw the bolt solid.
                NSGraphicsContext.current?.compositingOperation = .destinationOut
                bolt.lineWidth = 2
                bolt.lineJoinStyle = .round
                NSColor.black.setStroke()
                bolt.stroke()
                NSGraphicsContext.current?.compositingOperation = .sourceOver
                NSColor.black.setFill()
                bolt.fill()
            }
            return true
        }
        image.isTemplate = true
        return image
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
