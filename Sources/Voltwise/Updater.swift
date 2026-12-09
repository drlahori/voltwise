import AppKit
import Foundation

/// Checks GitHub for newer Voltwise code and, when asked, runs update.sh
/// (quit → download → rebuild → reopen) from the folder the app was built in.
final class Updater: ObservableObject {
    static let shared = Updater()

    enum State: Equatable { case unknown, checking, upToDate, available, updating, failed(String) }
    @Published private(set) var state: State = .unknown
    /// First line of the newest change's description, shown as "What's new".
    @Published private(set) var whatsNew: String?

    /// Written into Info.plist by build-app.sh.
    private let sourceDir = Bundle.main.object(forInfoDictionaryKey: "VoltwiseSourceDir") as? String
    private let builtCommit = Bundle.main.object(forInfoDictionaryKey: "VoltwiseCommit") as? String
    private var timer: Timer?

    /// True for copies downloaded from GitHub Releases (they can't rebuild themselves).
    private let isRelease = (Bundle.main.object(forInfoDictionaryKey: "VoltwiseChannel") as? String) == "release"
    private let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    private var releasePage: URL?

    var canUpdate: Bool { isRelease || (sourceDir != nil && !(builtCommit ?? "").isEmpty) }

    private init() {
        check()
        // Check every 15 minutes, so a new version shows up soon after it's published.
        timer = Timer.scheduledTimer(withTimeInterval: 15 * 60, repeats: true) { [weak self] _ in self?.check() }
    }

    func check() {
        if isRelease { checkRelease(); return }
        guard canUpdate, let built = builtCommit else { return }
        if state == .updating { return }
        if state != .available { state = .checking }
        var req = URLRequest(url: URL(string: "https://api.github.com/repos/drlahori/voltwise/commits/main")!)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.timeoutInterval = 20
        URLSession.shared.dataTask(with: req) { [weak self] data, response, _ in
            let ok = (response as? HTTPURLResponse)?.statusCode == 200
            let json = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            let latest = json?["sha"] as? String ?? ""
            let message = (json?["commit"] as? [String: Any])?["message"] as? String
            let firstLine = message?.split(separator: "\n").first.map(String.init)
            DispatchQueue.main.async {
                guard let self else { return }
                if !ok || latest.isEmpty {
                    if self.state == .checking { self.state = .unknown }
                    return
                }
                if latest == built {
                    self.state = .upToDate
                    self.whatsNew = nil
                    return
                }
                self.state = .available
                self.whatsNew = firstLine
                self.notifyOnce(sha: latest, note: firstLine)
            }
        }.resume()
    }

    /// Downloaded copies: compare our version with the newest GitHub Release.
    private func checkRelease() {
        if state == .updating { return }
        if state != .available { state = .checking }
        var req = URLRequest(url: URL(string: "https://api.github.com/repos/drlahori/voltwise/releases/latest")!)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.timeoutInterval = 20
        URLSession.shared.dataTask(with: req) { [weak self] data, response, _ in
            let ok = (response as? HTTPURLResponse)?.statusCode == 200
            let json = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            let tag = (json?["tag_name"] as? String ?? "").trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
            let page = (json?["html_url"] as? String).flatMap(URL.init(string:))
            DispatchQueue.main.async {
                guard let self else { return }
                guard ok, !tag.isEmpty else {
                    if self.state == .checking { self.state = .unknown }
                    return
                }
                self.releasePage = page
                if tag.compare(self.appVersion, options: .numeric) == .orderedDescending {
                    self.state = .available
                    self.whatsNew = "Version \(tag)"
                    self.notifyOnce(sha: tag, note: self.whatsNew)
                } else {
                    self.state = .upToDate
                    self.whatsNew = nil
                }
            }
        }.resume()
    }

    /// One notification per new version, with an "Update now" button.
    private func notifyOnce(sha: String, note: String?) {
        let key = "lastUpdateNotified"
        guard Prefs.updateAlert, UserDefaults.standard.string(forKey: key) != sha else { return }
        UserDefaults.standard.set(sha, forKey: key)
        Notifier.post(id: "update", title: "A Voltwise update is ready",
                      body: note.map { "What's new: \($0)" } ?? "Click Update now to install it.",
                      category: Notifier.updateCategory)
    }

    /// Starts update.sh in the background. It quits Voltwise, so this app closes and
    /// the new version opens by itself when the build finishes (about a minute).
    func update() {
        if isRelease {
            // Download and install with install.sh (curl downloads aren't quarantined,
            // so macOS doesn't block the new copy). It quits and reopens Voltwise.
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/bin/bash")
            p.arguments = ["-c", "nohup bash -c 'curl -fsSL https://raw.githubusercontent.com/drlahori/voltwise/main/install.sh | bash' > /tmp/voltwise-update.log 2>&1 &"]
            do {
                try p.run()
                state = .updating
            } catch {
                NSWorkspace.shared.open(releasePage ?? URL(string: "https://github.com/drlahori/voltwise/releases/latest")!)
            }
            return
        }
        guard let dir = sourceDir else { return }
        let script = (dir as NSString).appendingPathComponent("update.sh")
        guard FileManager.default.isExecutableFile(atPath: script) else {
            state = .failed("Couldn't find update.sh in \(dir)")
            return
        }
        let logFile = (dir as NSString).appendingPathComponent("build/update.log")
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/bash")
        // nohup + & so the update keeps running after Voltwise quits.
        p.arguments = ["-c", "nohup \"$0\" > \"$1\" 2>&1 &", script, logFile]
        var env = ProcessInfo.processInfo.environment
        env["PATH"] = "/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin:/usr/local/bin"
        p.environment = env
        do {
            try p.run()
            state = .updating
        } catch {
            state = .failed("Couldn't start the update: \(error.localizedDescription)")
        }
    }
}
