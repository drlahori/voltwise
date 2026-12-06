import ServiceManagement

/// Opens Voltwise automatically when you log in (Apple's own Login Items).
enum LaunchAtLogin {
    static var isOn: Bool { SMAppService.mainApp.status == .enabled }
    /// macOS wants the user to allow it in System Settings → Login Items.
    static var needsApproval: Bool { SMAppService.mainApp.status == .requiresApproval }

    static func set(_ on: Bool) {
        if on { try? SMAppService.mainApp.register() } else { try? SMAppService.mainApp.unregister() }
    }

    /// First launch: switch it on once, so Voltwise is there after a restart.
    /// After a rebuild, re-register so macOS points at the new copy.
    static func setUpOnLaunch() {
        let d = UserDefaults.standard
        if !d.bool(forKey: "launchAtLoginAsked") {
            d.set(true, forKey: "launchAtLoginAsked")
            d.set(true, forKey: "launchAtLoginWanted")
        }
        if d.bool(forKey: "launchAtLoginWanted") && !isOn { set(true) }
    }

    static func remember(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: "launchAtLoginWanted")
        set(on)
    }

    static func openSettings() { SMAppService.openSystemSettingsLoginItems() }
}
