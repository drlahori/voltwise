import AppKit
import SwiftUI

@main
struct BatteryBuddyApp: App {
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
        // A single Text renders most reliably inside a menu bar label.
        Text("\(Image(systemName: symbol))\(suffix)")
    }

    private var suffix: String {
        guard let s = monitor.current else { return "" }
        var parts: [String] = []
        if showPercent { parts.append("\(s.percent)%") }
        if showTime, let e = monitor.estimate { parts.append(Fmt.minutes(e.minutes)) }
        return parts.isEmpty ? "" : " " + parts.joined(separator: " · ")
    }

    private var symbol: String {
        guard let s = monitor.current else { return "battery.0percent" }
        if s.isPluggedIn { return "battery.100percent.bolt" }
        switch s.percent {
        case ..<13: return "battery.0percent"
        case ..<38: return "battery.25percent"
        case ..<63: return "battery.50percent"
        case ..<88: return "battery.75percent"
        default: return "battery.100percent"
        }
    }
}

/// Opens (or brings forward) the dashboard window.
enum DashboardWindow {
    private static var window: NSWindow?

    static func show(monitor: BatteryMonitor) {
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 780, height: 560),
                             styleMask: [.titled, .closable, .miniaturizable, .resizable],
                             backing: .buffered, defer: false)
            w.title = "Battery Buddy"
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: DashboardView().environmentObject(monitor))
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
