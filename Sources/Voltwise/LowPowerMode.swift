import Foundation

/// Shows whether macOS Low Power Mode is on, and switches it.
/// Switching uses Apple's own `pmset` tool, so macOS asks for your password.
final class LowPowerMode: ObservableObject {
    static let shared = LowPowerMode()

    @Published private(set) var isOn = ProcessInfo.processInfo.isLowPowerModeEnabled

    private init() {
        NotificationCenter.default.addObserver(forName: .NSProcessInfoPowerStateDidChange,
                                               object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            let now = ProcessInfo.processInfo.isLowPowerModeEnabled
            if now != self.isOn, Prefs.lowPowerAlert {
                Notifier.post(id: "lowPower",
                              title: now ? "Low Power Mode on" : "Low Power Mode off",
                              body: now ? "Your Mac will run a little slower to make the battery last longer."
                                        : "Your Mac is back to full speed.")
            }
            self.isOn = now
        }
    }

    func set(_ on: Bool) {
        let script = "do shell script \"/usr/bin/pmset -a lowpowermode \(on ? 1 : 0)\" with administrator privileges"
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)   // nil error if cancelled is fine
        isOn = ProcessInfo.processInfo.isLowPowerModeEnabled
    }
}
