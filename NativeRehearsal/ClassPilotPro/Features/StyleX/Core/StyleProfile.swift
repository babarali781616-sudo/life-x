import Foundation

struct StyleProfileIssue: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

enum StyleQuantity: String, CaseIterable {
    case age, height, weight, goal, shoulders, chest, waist, hips, neck, arms, torso, legLength
    static let basics: [Self] = [.age, .height, .weight, .goal]
    static let measurements: [Self] = [.shoulders, .chest, .waist, .hips, .neck, .arms, .torso, .legLength]

    var label: String {
        switch self {
        case .height: return "Height, approx. (cm)"
        case .weight: return "Weight (kg)"
        case .goal: return "Goal weight (kg)"
        case .age: return "Age (years)"
        case .legLength: return "Leg length (cm)"
        case .arms: return "Arms, upper circumference (cm)"
        default: return rawValue.capitalized + " (cm)"
        }
    }

    func validate(_ value: Double) throws {
        guard value.isFinite, value > 0, value <= 1000 else {
            throw StyleProfileIssue("Check \(label). Enter a positive number up to 1000, or leave it blank.")
        }
        if self == .age && (value.rounded() != value || value > 150) {
            throw StyleProfileIssue("Age must be a whole number from 1 to 150, or blank.")
        }
    }
}

enum StyleHemisphere: String, CaseIterable, Codable {
    case northern = "Northern", southern = "Southern"

    func season(month: Int) -> String {
        let seasons = self == .northern
            ? ["Winter", "Spring", "Summer", "Autumn"]
            : ["Summer", "Autumn", "Winter", "Spring"]
        guard (1...12).contains(month) else { return "Unknown" }
        return seasons[(month % 12) / 3]
    }
}

struct StyleProfile: Codable, Equatable {
    static let fashionChoices = ["Casual", "Smart casual", "Classic", "Minimalist", "Traditional Pakistani",
                                "Streetwear", "Athleisure", "Formal", "Old Money", "Modern Eastern", "Classic Menswear", "Quiet Luxury", "Clean Casual", "Contemporary University Style"]
    static let occasionChoices = ["Campus", "Everyday", "Work", "Family gatherings", "Weddings", "Evening events", "Sport"]
    static let budgets = ["Under Rs 3,000", "Rs 3,000–7,999", "Rs 8,000–14,999", "Rs 15,000 and above"]

    var name = "Babar Ali"
    var gender = "Male"
    var location = "Punjab, Pakistan"
    var occupation = "University student"
    var bodyShape = "Trapezoid"
    var faceShape = "Diamond"
    var automaticShape: Bool?
    var measurementHistory: [MeasurementRecord]?
    var reassessFace = true
    var colourTraits: ColourTraits?
    var complexion = "Tanned"
    var skinTone = ""
    var undertone = ""
    var hemisphere = StyleHemisphere.northern
    var quantities: [String: Double] = ["age": 20, "height": 170.18, "weight": 60, "goal": 65]
    static let initialStyles = ["Minimalist", "Old Money", "Smart casual", "Modern Eastern", "Classic Menswear", "Quiet Luxury", "Clean Casual", "Contemporary University Style"]
    var styles = Self.initialStyles
    var occasions: [String] = []
    var budget = ""

    subscript(_ quantity: StyleQuantity) -> Double? {
        get { quantities[quantity.rawValue] }
        set { quantities[quantity.rawValue] = newValue }
    }

    // Optional tailoring measurements and the provisional face-shape flag are excluded.
    var completion: (filled: Int, total: Int) {
        let text = [name, gender, location, occupation, bodyShape, faceShape, complexion, skinTone, undertone, budget]
        let filled = text.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count
            + StyleQuantity.basics.filter { self[$0] != nil }.count
            + [styles, occasions].filter { !$0.isEmpty }.count
        return (filled, text.count + StyleQuantity.basics.count + 2)
    }

    func validate() throws {
        try colourTraits?.validate()
        if let history = measurementHistory {
            guard history.count <= 500, Set(history.map(\.id)).count == history.count else {
                throw StyleProfileIssue("Export your profile and remove older measurement entries before adding more.")
            }
            for entry in history {
                for (key, value) in entry.values {
                    guard let field = StyleQuantity(rawValue: key), StyleQuantity.measurements.contains(field) else {
                        throw StyleProfileIssue("Invalid measurement history.")
                    }
                    try field.validate(value)
                }
            }
        }
        for (key, value) in quantities {
            guard let field = StyleQuantity(rawValue: key) else { throw StyleProfileIssue("Unrecognized measurement in profile.") }
            try field.validate(value)
        }
        for field in [name, gender, location, occupation, bodyShape, faceShape, complexion, skinTone, undertone] {
            guard field.count <= 200 else { throw StyleProfileIssue("Use at most 200 characters per profile field.") }
        }
        func allowed(_ values: [String], choices: [String]) -> Bool {
            Set(values).count == values.count && Set(values).isSubset(of: choices)
        }
        guard allowed(styles, choices: Self.fashionChoices), allowed(occasions, choices: Self.occasionChoices),
              budget.isEmpty || Self.budgets.contains(budget) else {
            throw StyleProfileIssue("The profile contains an unrecognized or repeated preference.")
        }
    }
}

// Keep uncommitted numerical text in the form. A partial edit can never silently save an old value.
struct StyleProfileDraft {
    var profile: StyleProfile
    var numbers: [StyleQuantity: String]

    init(_ current: StyleProfile) {
        profile = current
        numbers = Dictionary(uniqueKeysWithValues: StyleQuantity.allCases.map { key in
            guard let value = current[key] else { return (key, "") }
            let text = value == value.rounded() ? String(Int(value)) : String(value)
            return (key, text)
        })
    }

    func resolved() throws -> StyleProfile {
        var result = profile
        for key in StyleQuantity.allCases {
            let text = numbers[key, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)
            if text.isEmpty { result[key] = nil; continue }
            let decimal = text.replacingOccurrences(of: ",", with: ".")
            guard decimal.allSatisfy({ "0123456789.eE+-".contains($0) }), let value = Double(decimal) else {
                throw StyleProfileIssue("Check \(key.label). Enter a number, or leave it blank.")
            }
            try key.validate(value)
            result[key] = value
        }
        for key in [\StyleProfile.name, \.gender, \.location, \.occupation, \.bodyShape, \.faceShape, \.complexion, \.skinTone, \.undertone] {
            result[keyPath: key] = result[keyPath: key].trimmingCharacters(in: .whitespacesAndNewlines)
        }
        try result.validate()
        return result
    }
}
