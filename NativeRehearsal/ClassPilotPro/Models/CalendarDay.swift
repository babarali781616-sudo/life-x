import Foundation

struct InputError: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

enum Day {
    static let utc: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0)!
        return c
    }()
    static func calendar(_ zone: TimeZone) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = zone
        return c
    }
    static func key(_ date: Date = Date(), zone: TimeZone = .current) -> String {
        let c = calendar(zone).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }
    static func date(_ key: String, zone: TimeZone = .current) -> Date? {
        let bytes = Array(key.utf8)
        guard bytes.count == 10, bytes[4] == 45, bytes[7] == 45 else { return nil }
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...9999).contains(parts[0]) else { return nil }
        let c = calendar(zone)
        let dc = DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12)
        guard let date = c.date(from: dc), self.key(date, zone: zone) == key else { return nil }
        return date
    }
    static func offset(_ key: String, _ n: Int, unit: Calendar.Component = .day) -> String {
        guard let origin = date(key, zone: utc.timeZone),
              let target = utc.date(byAdding: unit, value: n, to: origin) else { return key }
        return self.key(target, zone: utc.timeZone)
    }
    static func monthStart(_ key: String) -> String { String(key.prefix(7)) + "-01" }
    static func monthEnd(_ key: String) -> String { offset(offset(monthStart(key), 1, unit: .month), -1) }
    static func count(_ first: String, _ last: String) -> Int {
        guard first <= last, let a = date(first, zone: utc.timeZone), let b = date(last, zone: utc.timeZone) else { return 0 }
        return (utc.dateComponents([.day], from: a, to: b).day ?? -1) + 1
    }
    static func weekday(_ key: String) -> Int {
        guard let date = date(key, zone: utc.timeZone) else { return 1 }
        return utc.component(.weekday, from: date)
    }
    private static let formatters = NSCache<NSString, DateFormatter>()
    static func title(_ key: String, _ template: String = "d MMM yyyy") -> String {
        guard let date = date(key, zone: utc.timeZone) else { return key }
        let cacheKey = (Locale.current.identifier + "/" + template) as NSString
        if let cached = formatters.object(forKey: cacheKey) { return cached.string(from: date) }
        let f = DateFormatter()
        f.locale = .current
        f.calendar = utc
        f.timeZone = utc.timeZone
        f.setLocalizedDateFormatFromTemplate(template)
        formatters.setObject(f, forKey: cacheKey)
        return f.string(from: date)
    }
    static func validTime(_ input: String?) -> Bool {
        guard let input = input else { return true }
        let p = input.split(separator: ":")
        guard p.count == 2, let h = Int(p[0]), let m = Int(p[1]) else { return false }
        return (0..<24).contains(h) && (0..<60).contains(m) && String(format: "%02d:%02d", h, m) == input
    }
}

enum Units {
    // A representation bound keeps sums and formatting exact on 64-bit Intel.
    static let maxEntry = 1_000_000_000_000
    static func parse(_ input: String, places: Int, label: String, allowZero: Bool = true) throws -> Int {
        let s = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = s.split(separator: ".", omittingEmptySubsequences: false)
        guard !s.isEmpty, s.utf8.contains(where: { (48...57).contains($0) }),
              parts.count <= 2, parts.allSatisfy({ $0.utf8.allSatisfy { (48...57).contains($0) } }),
              parts.count == 1 || parts[1].count <= places else {
            throw InputError("\(label) needs a nonnegative number with up to \(places) decimal places.")
        }
        let whole = String(parts[0].isEmpty ? "0" : String(parts[0]))
        let fraction = parts.count == 2 ? String(parts[1]) : ""
        let digits = whole + fraction + String(repeating: "0", count: places - fraction.count)
        guard let result = Int(digits), result <= maxEntry, allowZero || result > 0 else {
            throw InputError("Check the value entered for \(label.lowercased()).")
        }
        return result
    }
    static func text(_ value: Int, places: Int, fixed: Bool = false) -> String {
        let scale = places == 3 ? 1000 : 100
        let fraction = String(format: "%0*d", places, value % scale)
        let tail = fixed ? fraction : String(fraction.reversed().drop(while: { $0 == "0" }).reversed())
        return "\(value / scale)" + (tail.isEmpty ? "" : "." + tail)
    }
    static func grams(_ mg: Int) -> String { text(mg, places: 3) + " g" }
    static func money(_ paisa: Int, fixed: Bool = false) -> String { "Rs " + text(paisa, places: 2, fixed: fixed) }
}

extension String {
    var clean: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var optional: String? { clean.isEmpty ? nil : clean }
}
