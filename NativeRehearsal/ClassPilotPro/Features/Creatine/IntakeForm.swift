import SwiftUI

@MainActor
struct IntakeForm: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var entry: Intake
    @State private var grams: String
    @State private var time: String
    init(entry: Intake) {
        _entry = State(initialValue: entry)
        _grams = State(initialValue: entry.amountMg == 0 ? "" : Units.text(entry.amountMg, places: 3))
        _time = State(initialValue: entry.time ?? "")
    }
    var body: some View {
        EditorShell("Log intake · \(vm.data.profile(entry.personID).displayName)", save: save) {
            DayField(label: "Local date", key: $entry.date)
            Field(label: "Amount (g)", text: $grams, hint: "Enter grams")
            Field(label: "Time (optional, HH:mm)", text: $time)
            Field(label: "Product or brand (optional)", text: $entry.product)
            Field(label: "Note (optional)", text: $entry.note)
        }
    }
    func save() throws {
        var value = entry
        let name = vm.data.profile(value.personID).displayName
        guard value.date <= vm.today else { throw InputError("Select today or an earlier intake date.") }
        value.amountMg = try Units.parse(grams, places: 3, label: "Intake amount", allowZero: false)
        value.time = time.optional
        guard Day.validTime(value.time) else { throw InputError("Use a 24-hour time such as 18:30.") }
        value.updatedAt = Date().timeIntervalSince1970
        if value.amountMg >= 50_000 && !confirm("Confirm the amount", "Record \(Units.grams(value.amountMg)) for \(name) on \(value.date)? Check the unit and decimal point.", action: "Use amount") { throw UserCancelled() }
        let conflict = vm.data.skips.contains { $0.personID == value.personID && $0.date == value.date }
        if conflict && !confirm("Replace \(name)’s skipped marker?", "Saving this intake makes \(value.date) a Taken day and removes the skipped marker and its note.", action: "Replace marker") { throw UserCancelled() }
        try vm.update("Saved intake for \(name)") { try $0.record(value, replace: conflict) }
    }
}
@MainActor
struct SkipForm: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State var skip: Skip
    init(skip: Skip) { _skip = State(initialValue: skip) }
    var body: some View {
        EditorShell("Mark skipped · \(vm.data.profile(skip.personID).displayName)", button: "Save skipped day", save: save) {
            DayField(label: "Local date", key: $skip.date)
            Field(label: "Note (optional)", text: $skip.note)
        }
    }
    func save() throws {
        let name = vm.data.profile(skip.personID).displayName
        guard skip.date <= vm.today else { throw InputError("Select today or an earlier date.") }
        let count = vm.data.intakes.filter { $0.personID == skip.personID && $0.date == skip.date }.count
        if count > 0 && !confirm("Replace \(name)’s \(count) dose entries?", "This removes all \(count) doses on \(skip.date) and records one Skipped day.", action: "Replace doses") { throw UserCancelled() }
        try vm.update("Saved skipped day for \(name)") { try $0.markSkipped(skip, replace: count > 0) }
    }
}
