import Foundation

enum RoutinePeriod: String, Codable, CaseIterable {
    case morning = "Morning", evening = "Evening", weekly = "Weekly", monthly = "Monthly"
    func bucket(_ date: Date, calendar: Calendar = .current) -> String {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = calendar.timeZone
        c.firstWeekday = 2
        let anchor = self == .weekly ? c.dateInterval(of: .weekOfYear, for: date)?.start ?? date : date
        let d = c.dateComponents([.year,.month,.day], from: anchor)
        return String(format:"%04d-%02d-%02d",d.year!,d.month!, self == .monthly ? 1 : d.day!)
    }
}
struct LooksTask: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var period: RoutinePeriod
    var disciplineID: String?
    init(_ title: String, _ period: RoutinePeriod, id: UUID = UUID()) { self.title = title; self.period = period; self.id = id }
}
enum LookLogKind: String, CaseIterable, Codable {
    case grooming = "Grooming", hair = "Hairstyle", beard = "Beard", skin = "Skincare", fit = "Clothing fit"
    case milestone = "Milestone", posture = "Posture & recovery", photo = "Photo", fragrance = "Fragrance", hygiene = "Hygiene"
}
struct LookLog: Codable, Equatable, Identifiable {
    var id = UUID()
    var date = Date()
    var kind: LookLogKind
    var note: String
    var photoView: String?
    var photoID: UUID?
}
enum SupplyKind: String, CaseIterable, Codable {
    case skin = "Skincare", hair = "Hair styling", tools = "Grooming equipment", trimmer = "Trimmer", comb = "Comb"
    case eyewear = "Eyewear", fragrance = "Fragrance", tailor = "Clothing alteration"
}
struct LookSupply: Codable, Equatable, Identifiable {
    var id = UUID()
    var name: String
    var kind: SupplyKind
    var owned = false
    var priority = "Normal"
    var pricePKR: Double?
    var replaceOn: Date?
    var uses = 0
    var lastUse: Date?
}

struct LooksData: Codable, Equatable {
    var lifestylePlanner:LifestyleBook?
    var fashionRadar:FashionRadar?
    var stylistBook:StylistBook?
    var wardrobeLedger: WardrobeLedger?
    var seasonalSettings: SeasonalSettings?
    var colourNotebook: ColourNotebook?
    var hairline = "Receding"
    var density = "Thinning"
    var texture = "Unspecified"
    var hairLength = "Unspecified"
    var maintenance = "Low"
    var growth = "Unspecified"
    var beardPreference = "Open to options"
    var lifestyle = "University student, gym enthusiast and cybersecurity learner"
    var budget = "Student-friendly"
    var desired = "Clean, confident, masculine, elegant, athletic and modern"
    var concerns = "Tanning and dark circles"
    var priorities: [String] = []
    var selected: [String:String] = [:]
    var skinNotes: [String:String] = [:]
    var paused = false
    var reminderOn = false
    var reminderMinute = 8 * 60
    var spendingLimit: Double?
    var tasks = LooksData.starterTasks
    var checks: [String:Set<UUID>] = [:]
    var entries: [LookLog] = []
    var supplies: [LookSupply] = []
    var cards: [TailorCard] = []

    static let starterTasks: [LooksTask] = {
        let sets: [(RoutinePeriod,[String])] = [
            (.morning,["Oral hygiene","Gentle cleansing","Moisturizing","Sun protection","Hair styling","Beard grooming","Outfit selection","Personal hygiene"]),
            (.evening,["Gentle cleansing","Moisturizing","Oral hygiene","Prepare tomorrow’s clothes"]),
            (.weekly,["Nail care","Beard maintenance","Wardrobe organization","Clean grooming equipment","Review progress"])]
        var list: [LooksTask] = []
        for (period, names) in sets {
            for name in names {
                let uuid = UUID(uuidString: String(format:"52A40A00-0000-4000-8000-%012d",list.count + 1))!
                list.append(LooksTask(name,period,id:uuid))
            }
        }
        return list
    }()
    func completed(_ task: LooksTask, on date: Date) -> Bool {
        checks[task.period.bucket(date), default: []].contains(task.id)
    }
    mutating func setDone(_ task: LooksTask, date: Date, done: Bool) throws {
        guard !paused, tasks.contains(where: { $0.id == task.id && $0.disciplineID == nil }) else { throw StyleProfileIssue("Resume tracking or open the linked Discipline task.") }
        let key = task.period.bucket(date)
        if done { checks[key,default:[]].insert(task.id) } else { checks[key]?.remove(task.id) }
        if checks[key]?.isEmpty == true { checks[key] = nil }
    }
    mutating func removeTask(_ id: UUID) {
        tasks.removeAll { $0.id == id }
        for key in Array(checks.keys) { checks[key]?.remove(id); if checks[key]?.isEmpty == true { checks[key] = nil } }
    }
    mutating func record(_ kind: LookLogKind, _ note: String) {
        guard !paused else { return }
        entries.append(LookLog(kind:kind,note:note))
    }
    func validate() throws {
        try lifestylePlanner?.validate()
        if let b=lifestylePlanner {
            let existing=Set(entries.compactMap(\.photoID)+[colourNotebook?.photoID,stylistBook?.study?.photo].compactMap{$0}).union(fashionRadar?.photoIDs ?? [])
            guard b.photos.isDisjoint(with:existing) else{throw StyleProfileIssue("Shopping photos require independent references.")}
        }
        try fashionRadar?.validate()
        if let r=fashionRadar, !r.photoIDs.isDisjoint(with:Set(entries.compactMap(\.photoID)+[colourNotebook?.photoID,stylistBook?.study?.photo].compactMap{$0})) {throw StyleProfileIssue("Moodboard photos need separate references.")}
        try stylistBook?.validate()
        if let id=stylistBook?.study?.photo, id==colourNotebook?.photoID || entries.contains(where:{$0.photoID==id}) {
            throw StyleProfileIssue("A stylist study needs its own photo reference.")
        }
        try WardrobeRules.validate(self)
        try seasonalSettings?.validate()
        try colourNotebook?.validate()
        let links = tasks.compactMap(\.disciplineID)
        let titles = tasks.map { $0.period.rawValue + "|" + $0.title.trimmingCharacters(in:.whitespacesAndNewlines).lowercased() }
        let taskIDs = Set(tasks.map(\.id))
        guard (0..<1440).contains(reminderMinute), tasks.count <= 400, taskIDs.count == tasks.count,
              Set(links).count == links.count, Set(titles).count == titles.count,
              tasks.allSatisfy({ !$0.title.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && $0.title.count <= 160 }),
              checks.values.allSatisfy({ $0.isSubset(of: taskIDs) }),
              entries.count <= 30000, Set(entries.map(\.id)).count == entries.count,
              entries.allSatisfy({ $0.note.count <= 4000 }),
              supplies.count <= 2000, Set(supplies.map(\.id)).count == supplies.count,
              supplies.allSatisfy({ !$0.name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && $0.uses >= 0 && validCost($0.pricePKR) }),
              validCost(spendingLimit), cards.count <= 500, Set(cards.map(\.id)).count == cards.count else {
            throw StyleProfileIssue("Check for duplicate tasks, links or invalid entries, budgets and collection sizes.")
        }
    }
    private func validCost(_ n: Double?) -> Bool { n.map { $0.isFinite && (0...100000000).contains($0) } ?? true }
}
