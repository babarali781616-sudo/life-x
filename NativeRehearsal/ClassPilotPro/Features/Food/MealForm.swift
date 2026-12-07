import SwiftUI

@MainActor
struct MealForm: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var meal: Meal
    @State private var price: String
    @State private var time: String
    @State private var origin: MealSource
    let existing: Bool
    init(meal: Meal, existing: Bool) {
        _meal = State(initialValue: meal)
        _price = State(initialValue: existing && meal.status == .ate ? Units.text(meal.paisa, places: 2) : "")
        _time = State(initialValue: meal.time ?? "")
        _origin = State(initialValue: meal.source == .outside ? .outside : .mess)
        self.existing = existing
    }
    var body: some View {
        EditorShell(existing ? "Edit meal" : "New meal", save: save) {
            DayField(label: "Meal date", key: $meal.date)
            Segment(values: MealType.allCases, selection: $meal.type) { $0.rawValue }
            Segment(values: [MealStatus.ate,.skipped], selection: $meal.status) { $0 == .ate ? "Eaten" : "Skipped" }
            if meal.status == .ate {
                Text("Food source").font(.caption).foregroundColor(Ink.dim)
                Segment(values: [MealSource.mess,.outside], selection: $origin) { $0.rawValue }
                    .onChange(of: origin) { _ in price = "" }
                Field(label: "Actual amount paid (Rs)", text: $price, hint: "Enter 0 for a free meal")
                if let suggestion = vm.data.priceSuggestion(origin) {
                    Button("Use last \(origin.rawValue) price · \(Units.money(suggestion))") { price = Units.text(suggestion, places: 2) }
                }
                if origin == .outside { Field(label: "Place or vendor (optional)", text: $meal.vendor) }
            } else { Text("Not Applicable · Rs 0 recorded spend").foregroundColor(Ink.dim) }
            Field(label: "Time (optional, HH:mm)", text: $time)
            Field(label: "Food description (optional)", text: $meal.description)
            Field(label: "Note (optional)", text: $meal.note)
        }
    }
    func save() throws {
        var value = meal
        guard value.date <= vm.today else { throw InputError("Select today or an earlier meal date.") }
        value.time = time.optional
        guard Day.validTime(value.time) else { throw InputError("Use a 24-hour time such as 13:30.") }
        if value.status == .ate {
            value.paisa = try Units.parse(price, places: 2, label: "Actual amount paid")
            value.source = origin
        } else {
            value.paisa = 0
            value.source = .none
        }
        if value.source != .outside { value.vendor = "" }
        if vm.data.needsServingConfirmation(value) {
            guard confirm("Add another \(value.type.rawValue.lowercased())?", "A \(value.type.rawValue.lowercased()) record already exists for \(value.date). Keep both records?", action: "Keep both") else { throw UserCancelled() }
        }
        try vm.update("Meal saved") { $0.meals.put(value) }
    }
}
