import AppKit
import Darwin

/// One app and how hard it's working the processor (the main cause of battery drain).
struct AppUsage: Identifiable {
    let id: String        // the app's location on disk
    let name: String
    let icon: NSImage
    let cpuPercent: Double

    var impact: String { cpuPercent >= 50 ? "High" : cpuPercent >= 10 ? "Medium" : "Low" }
}

/// Every 20 s, measures processor time used by each app (helpers count toward their app)
/// and keeps the top 3. macOS doesn't give other apps its exact energy figures,
/// so processor use is a close stand-in.
final class AppUsageMonitor: ObservableObject {
    static let shared = AppUsageMonitor()

    @Published private(set) var top: [AppUsage] = []

    private var lastTimes: [pid_t: UInt64] = [:]   // nanoseconds of CPU time per process
    private var lastDate: Date?
    private var timer: Timer?
    private var names: [String: String] = [:]
    private var icons: [String: NSImage] = [:]
    private let timebase: mach_timebase_info_data_t = {
        var tb = mach_timebase_info_data_t()
        mach_timebase_info(&tb)
        return tb
    }()

    private init() {
        sample()
        timer = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in self?.sample() }
    }

    private func sample() {
        let now = Date()
        let interval = lastDate.map { now.timeIntervalSince($0) } ?? 0
        var times: [pid_t: UInt64] = [:]
        var perApp: [String: UInt64] = [:]

        for pid in allPIDs() {
            guard let t = cpuTime(pid) else { continue }   // other users' processes can't be read; skipped
            times[pid] = t
            guard interval > 0, let prev = lastTimes[pid], t >= prev, let app = appPath(pid) else { continue }
            perApp[app, default: 0] += t - prev
        }
        lastTimes = times
        lastDate = now
        guard interval > 0 else { return }

        top = perApp
            .map { path, ns in
                AppUsage(id: path, name: name(for: path), icon: icon(for: path),
                         cpuPercent: Double(ns) / 1e9 / interval * 100)
            }
            .filter { $0.cpuPercent >= 1 }
            .sorted { $0.cpuPercent > $1.cpuPercent }
            .prefix(3)
            .map { $0 }
    }

    private func allPIDs() -> [pid_t] {
        let n = proc_listallpids(nil, 0)
        guard n > 0 else { return [] }
        var pids = [pid_t](repeating: 0, count: Int(n) + 64)
        let count = pids.withUnsafeMutableBytes { proc_listallpids($0.baseAddress, Int32($0.count)) }
        return Array(pids.prefix(Int(max(0, count))))
    }

    private func cpuTime(_ pid: pid_t) -> UInt64? {
        var info = rusage_info_v2()
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                proc_pid_rusage(pid, RUSAGE_INFO_V2, $0)
            }
        }
        guard result == 0 else { return nil }
        let ticks = info.ri_user_time + info.ri_system_time
        return ticks * UInt64(timebase.numer) / UInt64(timebase.denom)
    }

    /// The outermost ".app" a process belongs to (so browser helpers count toward the browser).
    private func appPath(_ pid: pid_t) -> String? {
        var buf = [CChar](repeating: 0, count: 4096)
        guard proc_pidpath(pid, &buf, UInt32(buf.count)) > 0 else { return nil }
        let path = String(cString: buf)
        guard let r = path.range(of: ".app/") else { return nil }   // apps only, not system services
        let app = String(path[..<r.lowerBound]) + ".app"
        // Skip hidden macOS parts (loginwindow, Dock, ...) and Voltwise itself.
        if app.hasPrefix("/System/Library/") || app.hasPrefix("/Library/Apple/") { return nil }
        if app == Bundle.main.bundlePath { return nil }
        return app
    }

    private func name(for path: String) -> String {
        if let n = names[path] { return n }
        let n = FileManager.default.displayName(atPath: path)
            .replacingOccurrences(of: ".app", with: "")
        names[path] = n
        return n
    }

    private func icon(for path: String) -> NSImage {
        if let i = icons[path] { return i }
        let i = NSWorkspace.shared.icon(forFile: path)
        icons[path] = i
        return i
    }
}
