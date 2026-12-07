import Foundation

enum AttendanceStatus: String, Codable, CaseIterable { case present, missed }
enum MealType: String, Codable, CaseIterable {
    case breakfast = "Breakfast", lunch = "Lunch", dinner = "Dinner", snacks = "Snacks", other = "Other"
    var normallyOnce: Bool { self != .snacks && self != .other }
}
enum MealStatus: String, Codable { case ate, skipped }
enum MealSource: String, Codable { case mess = "Mess", outside = "Outside", none = "Not Applicable" }
enum DayState: String, CaseIterable { case taken = "Taken", skipped = "Skipped", blank = "Not recorded" }
enum PersonID: String, CaseIterable, Codable, Identifiable {
    case baber = "FAD6DFA5-7139-44B3-ACBA-89A6E42547E8"
    case ali = "93E32BA7-94AB-489C-98EC-5014DE3FB69D"
    init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        guard let uuid = UUID(uuidString: text), let value = Self(rawValue: uuid.uuidString.uppercased()) else {
            throw InputError("Unknown creatine profile UUID.")
        }
        self = value
    }
    func encode(to encoder: Encoder) throws {
        var value = encoder.singleValueContainer()
        try value.encode(rawValue)
    }
    var id: UUID { UUID(uuidString: rawValue)! }
    var name: String { self == .baber ? "Baber" : "Ali Hassan" }
}
struct Profile: Codable, Equatable, Identifiable {
    let id: PersonID
    var displayName: String
    var goalMg: Int?
}
struct Period: Codable, Equatable, Identifiable {
    var id = UUID().uuidString
    var weekday: Int
    var time: String
}
struct Session: Codable, Equatable, Identifiable {
    var id = UUID().uuidString
    var date = Day.key()
    var status = AttendanceStatus.present
    var note = ""
}
struct Course: Codable, Equatable, Identifiable {
    var id = UUID().uuidString
    var name = ""
    var code = ""
    var targetBP = 7500
    var planned: Int?
    var archived = false
    var schedule: [Period] = []
    var sessions: [Session] = []
}
struct Meal: Codable, Equatable, Identifiable {
    var id = UUID().uuidString
    var date = Day.key()
    var time: String?
    var type = MealType.breakfast
    var status = MealStatus.ate
    var source = MealSource.mess
    var paisa = 0
    var description = ""
    var vendor = ""
    var note = ""
    var createdAt = Date().timeIntervalSince1970
}
struct Intake: Codable, Equatable, Identifiable {
    var id = UUID().uuidString
    let personID: PersonID
    var date = Day.key()
    var time: String?
    var amountMg = 0
    var product = ""
    var note = ""
    var createdAt = Date().timeIntervalSince1970
    var updatedAt = Date().timeIntervalSince1970
}
struct Skip: Codable, Equatable, Identifiable {
    var id = UUID().uuidString
    let personID: PersonID
    var date = Day.key()
    var note = ""
    var createdAt = Date().timeIntervalSince1970
}
struct Preferences: Codable, Equatable {
    var defaultTargetBP = 7500
    var fixedPaisa = false
}
struct DataSet: Codable, Equatable {
    var courses: [Course] = []
    var meals: [Meal] = []
    var profiles = PersonID.allCases.map { Profile(id: $0, displayName: $0.name) }
    var intakes: [Intake] = []
    var skips: [Skip] = []
    var settings = Preferences()

    func profile(_ person: PersonID) -> Profile {
        profiles.first { $0.id == person } ?? Profile(id: person, displayName: person.name)
    }
    func needsServingConfirmation(_ value: Meal) -> Bool {
        guard value.type.normallyOnce else { return false }
        let original = meals.first { $0.id == value.id }
        if original?.date == value.date && original?.type == value.type { return false }
        return meals.contains { $0.id != value.id && $0.date == value.date && $0.type == value.type }
    }
    func priceSuggestion(_ source: MealSource) -> Int? {
        meals.filter { $0.status == .ate && $0.source == source }
            .max { $0.createdAt < $1.createdAt }?.paisa
    }
    mutating func record(_ entry: Intake, replace: Bool) throws {
        if intakes.contains(where: { $0.id == entry.id && $0.personID != entry.personID }) {
            throw InputError("A saved dose belongs to its original profile.")
        }
        let conflict = skips.contains { $0.personID == entry.personID && $0.date == entry.date }
        if conflict && !replace { throw InputError("Confirm replacing the skipped day with this intake.") }
        skips.removeAll { $0.personID == entry.personID && $0.date == entry.date }
        intakes.put(entry)
    }
    mutating func markSkipped(_ entry: Skip, replace: Bool) throws {
        if skips.contains(where: { $0.id == entry.id && $0.personID != entry.personID }) {
            throw InputError("A skipped day belongs to its original profile.")
        }
        let conflict = intakes.contains { $0.personID == entry.personID && $0.date == entry.date }
        if conflict && !replace { throw InputError("Confirm removing the doses on this day.") }
        if let other = skips.first(where: { $0.personID == entry.personID && $0.date == entry.date }), other.id != entry.id {
            throw InputError("This person already has a skipped marker on that date. Edit the existing day.")
        }
        intakes.removeAll { $0.personID == entry.personID && $0.date == entry.date }
        skips.put(entry)
    }
}
extension Array where Element: Identifiable {
    mutating func put(_ element: Element) {
        if let index = firstIndex(where: { $0.id == element.id }) { self[index] = element }
        else { append(element) }
    }
}
