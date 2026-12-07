import Foundation

struct BackupFile: Codable {
    var app = "ClassPilot Pro"
    var version = 4
    var exportedAt: String
    var data: DataSet
    enum Meta: String, CodingKey { case app, version, exportedAt }
    init(_ data: DataSet) {
        exportedAt = ISO8601DateFormatter().string(from: Date())
        self.data = data
    }
    init(from decoder: Decoder) throws {
        let m = try decoder.container(keyedBy: Meta.self)
        app = try m.decode(String.self, forKey: .app)
        version = try m.decode(Int.self, forKey: .version)
        exportedAt = try m.decode(String.self, forKey: .exportedAt)
        let dateFormat = ISO8601DateFormatter()
        let basic = dateFormat.date(from: exportedAt)
        dateFormat.formatOptions.insert(.withFractionalSeconds)
        guard basic != nil || dateFormat.date(from: exportedAt) != nil else { throw InputError("Invalid export timestamp.") }
        data = try DataSet(from: decoder)
    }
    func encode(to encoder: Encoder) throws {
        var m = encoder.container(keyedBy: Meta.self)
        try m.encode(app, forKey: .app); try m.encode(version, forKey: .version); try m.encode(exportedAt, forKey: .exportedAt)
        try data.encode(to: encoder)
    }
}
struct ImportFile: Identifiable {
    let id = UUID()
    let version: Int
    let data: DataSet
    let hasPreferences: Bool
    var counts: String {
        "\(data.courses.count) courses · \(data.courses.reduce(0) { $0 + $1.sessions.count }) sessions · \(data.meals.count) meals · \(data.intakes.count) doses · \(data.skips.count) skipped days"
    }
    func applied(to old: DataSet, replace: Bool) throws -> DataSet {
        if replace { try data.validate(); return data }
        var result = old
        let owner = Dictionary(uniqueKeysWithValues: old.courses.flatMap { course in
            course.sessions.map { ($0.id, course.id) }
        })
        for var c in data.courses {
            for s in c.sessions where owner[s.id] != nil && owner[s.id] != c.id {
                throw InputError("A session ID belongs to a different course. Merge cancelled.")
            }
            if let local = result.courses.first(where: { $0.id == c.id }) {
                var sessions = local.sessions
                for s in c.sessions { sessions.put(s) }
                c.sessions = sessions
                if version < 3 { c.archived = local.archived; c.schedule = local.schedule }
            }
            result.courses.put(c)
        }
        for m in data.meals { result.meals.put(m) }
        if hasPreferences { result.settings = data.settings }
        if version == 4 {
            result.profiles = data.profiles
            for d in data.intakes {
                try result.record(d, replace: false)
            }
            for s in data.skips {
                try result.markSkipped(s, replace: false)
            }
        }
        try result.validate()
        return result
    }
}

enum Backups {
    struct Header: Decodable { let app: String; let version: Int }
    static func encode(_ data: DataSet) throws -> Data {
        try data.validate()
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try e.encode(BackupFile(data))
    }
    static func decode(_ bytes: Data) throws -> ImportFile {
        let d = JSONDecoder()
        let h = try d.decode(Header.self, from: bytes)
        guard (1...4).contains(h.version), ["ClassPilot", "ClassPilot Pro", "ClassPilotPro"].contains(h.app) else {
            throw InputError("Select a ClassPilot JSON backup, version 1 through 4.")
        }
        if h.version == 4 {
            let data = try d.decode(BackupFile.self, from: bytes).data
            try data.validate()
            return ImportFile(version: 4, data: data, hasPreferences: true)
        }
        let old = try d.decode(LegacyBackup.self, from: bytes)
        var data = DataSet()
        data.courses = try old.courses.map { try $0.course() }
        data.meals = try (old.meals ?? []).map { try $0.meal(version: h.version) }
        if let settings = old.settings { data.settings = settings }
        try data.validate()
        return ImportFile(version: h.version, data: data, hasPreferences: old.settings != nil)
    }
}

private struct LegacyBackup: Decodable {
    let courses: [LegacyCourse]
    let meals: [LegacyMeal]?
    let settings: Preferences?
}
private struct LegacyCourse: Decodable {
    let id, name: String
    let code: String?
    let target, targetPercent, threshold: LegacyNumber?
    let targetBP: Int?
    let planned: Int?
    let archived: Bool?
    let schedule: [Period]?
    let sessions: [LegacySession]
    func course() throws -> Course {
        let bp: Int
        if let x = targetBP { bp = x }
        else if let x = target ?? targetPercent ?? threshold { bp = try Units.parse(x.text, places: 2, label: "Course target") }
        else { throw InputError("Missing attendance target for \(name).") }
        return Course(id: id, name: name, code: code ?? "", targetBP: bp, planned: planned, archived: archived ?? false,
                      schedule: schedule ?? [], sessions: sessions.map { Session(id: $0.id, date: $0.date, status: $0.status, note: $0.note ?? "") })
    }
}
private struct LegacySession: Decodable {
    let id, date: String
    let status: AttendanceStatus
    let note: String?
}
private struct LegacyMeal: Decodable {
    let id, date: String
    let type: MealType
    let status: String
    let source: String?
    let amount: LegacyNumber?
    let paisa, amountPaisa, costPaisa: Int?
    let description, notes, note, vendor, vendorName, time: String?
    let createdAt: LegacyTime?
    func meal(version: Int) throws -> Meal {
        let value: Int
        if let p = paisa ?? amountPaisa ?? costPaisa { value = p }
        else if let a = amount { value = try Units.parse(a.text, places: 2, label: "Meal cost") }
        else { throw InputError("Meal \(id) has no recorded amount.") }
        let state: MealStatus
        switch status.lowercased() {
        case "ate", "eaten": state = .ate
        case "skipped": state = .skipped
        default: throw InputError("Unknown meal status in meal \(id).")
        }
        let origin: MealSource
        if version < 3 { origin = state == .ate ? .mess : .none }
        else {
            switch source?.lowercased().filter({ $0.isLetter }) {
            case "mess": origin = .mess
            case "outside": origin = .outside
            case "notapplicable", "na", "none": origin = .none
            case nil where state == .skipped: origin = .none
            default: throw InputError("Unknown food source in meal \(id).")
            }
        }
        let timestamp = createdAt?.seconds ?? 0
        return Meal(id: id, date: date, time: time, type: type, status: state, source: origin, paisa: value,
                    description: description ?? "", vendor: vendor ?? vendorName ?? "", note: note ?? notes ?? "", createdAt: timestamp)
    }
}
private struct LegacyNumber: Decodable {
    let text: String
    init(from d: Decoder) throws {
        let c = try d.singleValueContainer()
        if let string = try? c.decode(String.self) { text = string }
        else { text = NSDecimalNumber(decimal: try c.decode(Decimal.self)).stringValue }
    }
}
private struct LegacyTime: Decodable {
    let seconds: Double
    init(from d: Decoder) throws {
        let c = try d.singleValueContainer()
        if let n = try? c.decode(Double.self) { seconds = n >= 100_000_000_000 ? n / 1000 : n; return }
        let s = try c.decode(String.self)
        let iso = ISO8601DateFormatter()
        if let date = iso.date(from: s) { seconds = date.timeIntervalSince1970; return }
        iso.formatOptions.insert(.withFractionalSeconds)
        guard let date = iso.date(from: s) else { throw InputError("Invalid meal creation timestamp.") }
        seconds = date.timeIntervalSince1970
    }
}
