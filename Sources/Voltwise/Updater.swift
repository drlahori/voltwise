import AppKit
import Foundation

/// Checks GitHub for newer Voltwise code and, when asked, runs update.sh
/// (quit → download → rebuild → reopen) from the folder the app was built in.
final class Updater: ObservableObject {
    static let shared = Updater()

    enum State: Equatable { case unknown, checking, upToDate, available, updating, failed(String) }
    @Published private(set) var state: State = .unknown

    /// Written into Info.plist by build-app.sh.
    private let sourceDir = Bundle.main.object(forInfoDictionaryKey: "VoltwiseSourceDir") as? String
    private let builtCommit = Bundle.main.object(forInfoDictionaryKey: "VoltwiseCommit") as? String
    private var timer: Timer?

    var canUpdate: Bool { sourceDir != nil && !(builtCommit ?? "").isEmpty }

    private init() {
        check()
        timer = Timer.scheduledTimer(withTimeInterval: 6 * 3600, repeats: true) { [weak self] _ in self?.check() }
    }

    func check() {
        guard canUpdate, let built = builtCommit else { return }
        if state == .updating { return }
        state = .checking
        var req = URLRequest(url: URL(string: "https://api.github.com/repos/drlahori/voltwise/commits/main")!)
        req.setValue("application/vnd.github.sha", forHTTPHeaderField: "Accept")   // reply is just the commit id
        req.timeoutInterval = 20
        URLSession.shared.dataTask(with: req) { [weak self] data, response, _ in
            let ok = (response as? HTTPURLResponse)?.statusCode == 200
            let latest = data.flatMap { String(data: $0, encoding: .utf8) }?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            DispatchQueue.main.async {
                guard let self else { return }
                if !ok || latest.isEmpty { self.state = .unknown; return }
                self.state = latest == built ? .upToDate : .available
            }
        }.resume()
    }

    /// Starts update.sh in the background. It quits Voltwise, so this app closes and
    /// the new version opens by itself when the build finishes (about a minute).
    func update() {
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
