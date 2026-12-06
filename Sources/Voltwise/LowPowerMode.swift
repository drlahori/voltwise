import Foundation

/// Shows whether macOS Low Power Mode is on, and switches it.
/// Switching uses Apple's own `pmset` tool. macOS asks for your password unless the
/// user turned on "Switch without asking for my password" in Settings.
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

    /// The one-time rule that lets Voltwise switch Low Power Mode without a password.
    /// It allows only these two exact commands, nothing else.
    static let rulePath = "/etc/sudoers.d/voltwise"
    var noPasswordSetUp: Bool { FileManager.default.fileExists(atPath: Self.rulePath) }

    func set(_ on: Bool) {
        if noPasswordSetUp, run("/usr/bin/sudo", ["-n", "/usr/bin/pmset", "-a", "lowpowermode", on ? "1" : "0"]) {
            isOn = ProcessInfo.processInfo.isLowPowerModeEnabled
            return
        }
        let script = "do shell script \"/usr/bin/pmset -a lowpowermode \(on ? 1 : 0)\" with administrator privileges"
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)   // nil error if cancelled is fine
        isOn = ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    /// Asks for the password ONE last time and adds the rule. Returns true if it worked.
    @discardableResult
    func allowWithoutPassword() -> Bool {
        let rule = "%admin ALL=(root) NOPASSWD: /usr/bin/pmset -a lowpowermode 0, /usr/bin/pmset -a lowpowermode 1"
        let tmp = "/tmp/voltwise-sudoers"
        let cmd = "echo '\(rule)' > \(tmp) && /usr/sbin/visudo -cf \(tmp) && "
                + "/usr/bin/install -m 0440 -o root -g wheel \(tmp) \(Self.rulePath); rm -f \(tmp)"
        let script = "do shell script \"\(cmd)\" with administrator privileges"
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)
        objectWillChange.send()
        return noPasswordSetUp
    }

    /// Removes the rule again (asks for the password).
    func removeNoPasswordRule() {
        let script = "do shell script \"rm -f \(Self.rulePath)\" with administrator privileges"
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)
        objectWillChange.send()
    }

    private func run(_ path: String, _ args: [String]) -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        do { try p.run(); p.waitUntilExit() } catch { return false }
        return p.terminationStatus == 0
    }
}
