import Foundation
import IOKit
import IOKit.ps

/// One reading of everything we know about the battery right now.
struct BatterySnapshot: Equatable {
    var date = Date()
    var percent: Int = 0
    var isPluggedIn = false
    var isCharging = false
    var isFullyCharged = false
    var systemTimeToEmpty: Int?   // minutes, macOS's own estimate
    var systemTimeToFull: Int?    // minutes, macOS's own estimate
    var condition: String?        // "Good", "Fair", "Check Battery"...
    var cycleCount: Int?
    var temperatureC: Double?
    var voltage: Double?          // volts
    var amperage: Double?         // amps, negative = discharging
    var adapterWatts: Int?
    var adapterName: String?
    var designCapacity: Int?      // mAh when new
    var maxCapacity: Int?         // mAh it can hold today
    var appleHealth: Int?         // Apple's own "Maximum Capacity" % (Apple silicon)
    var currentCapacity: Int?     // mAh in it right now

    /// Power flowing into (+) or out of (-) the battery, in watts.
    var batteryWatts: Double? {
        guard let v = voltage, let a = amperage else { return nil }
        return v * a
    }

    /// Full-charge capacity compared to when the battery was new.
    /// Uses Apple's own figure when available, so it matches System Settings.
    var healthPercent: Double? {
        if let a = appleHealth, a > 0 { return Double(min(100, a)) }
        guard let d = designCapacity, d > 0, let m = maxCapacity, m > 0 else { return nil }
        return min(100, Double(m) / Double(d) * 100)
    }

    /// A finer-grained charge level than the whole-number percentage, used for rate maths.
    var precisePercent: Double {
        if let c = currentCapacity, let m = maxCapacity, m > 0 { return Double(c) / Double(m) * 100 }
        return Double(percent)
    }
}

/// Reads battery data from public IOKit APIs. No special permissions needed.
enum BatteryReader {
    static func read() -> BatterySnapshot? {
        var snap = BatterySnapshot()
        guard readPowerSource(into: &snap) else { return nil }   // no battery (desktop Mac)
        readSmartBattery(into: &snap)
        return snap
    }

    private static func readPowerSource(into s: inout BatterySnapshot) -> Bool {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef]
        else { return false }

        for source in list {
            guard let d = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  d[kIOPSTypeKey] as? String == kIOPSInternalBatteryType
            else { continue }

            let cur = d[kIOPSCurrentCapacityKey] as? Int ?? 0
            let cap = d[kIOPSMaxCapacityKey] as? Int ?? 100
            s.percent = cap > 0 ? Int((Double(cur) / Double(cap) * 100).rounded()) : cur
            s.isPluggedIn = (d[kIOPSPowerSourceStateKey] as? String) == kIOPSACPowerValue
            s.isCharging = d[kIOPSIsChargingKey] as? Bool ?? false
            s.isFullyCharged = d[kIOPSIsChargedKey] as? Bool ?? false
            if let t = d[kIOPSTimeToEmptyKey] as? Int, t > 0 { s.systemTimeToEmpty = t }
            if let t = d[kIOPSTimeToFullChargeKey] as? Int, t > 0 { s.systemTimeToFull = t }
            s.condition = d[kIOPSBatteryHealthKey] as? String
            return true
        }
        return false
    }

    /// Deeper details (cycles, temperature, watts, health) from the AppleSmartBattery driver.
    private static func readSmartBattery(into s: inout BatterySnapshot) {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return }
        defer { IOObjectRelease(service) }

        var props: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &props, kCFAllocatorDefault, 0) == KERN_SUCCESS,
              let d = props?.takeRetainedValue() as? [String: Any]
        else { return }

        s.cycleCount = int(d["CycleCount"])
        if let t = int(d["Temperature"]) { s.temperatureC = Double(t) / 100 }
        if let v = int(d["Voltage"]) { s.voltage = Double(v) / 1000 }
        // InstantAmperage is the live reading on newer Macs; Amperage can lag or read 0.
        if let a = int(d["InstantAmperage"]) ?? int(d["Amperage"]), a != 0 { s.amperage = Double(a) / 1000 }
        s.designCapacity = int(d["DesignCapacity"])
        // Apple silicon reports MaxCapacity as a percentage, so prefer the raw mAh values.
        s.maxCapacity = int(d["AppleRawMaxCapacity"])
            ?? int(d["NominalChargeCapacity"])
            ?? int(d["MaxCapacity"]).flatMap { $0 > 100 ? $0 : nil }
        // The same "Maximum Capacity" % that System Settings shows (Apple silicon only).
        s.appleHealth = int(d["MaxCapacity"]).flatMap { $0 <= 100 ? $0 : nil }
        s.currentCapacity = int(d["AppleRawCurrentCapacity"])
            ?? int(d["CurrentCapacity"]).flatMap { $0 > 100 ? $0 : nil }
        if s.isPluggedIn, let adapter = d["AdapterDetails"] as? [String: Any] {
            s.adapterWatts = int(adapter["Watts"])
            s.adapterName = adapter["Name"] as? String
        }
    }

    /// Some registry values (like Amperage) are stored as unsigned 64-bit numbers holding a
    /// negative value, so we truncate to 32 bits to recover the sign.
    private static func int(_ value: Any?) -> Int? {
        guard let n = value as? NSNumber else { return nil }
        return Int(Int32(truncatingIfNeeded: n.int64Value))
    }
}
