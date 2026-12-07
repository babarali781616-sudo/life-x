import SwiftUI
import AppKit
import UniformTypeIdentifiers

enum ClearScope: Hashable {
    case attendance, food, creatine(PersonID), all
    static let options: [ClearScope] = [.attendance, .food, .creatine(.baber), .creatine(.ali), .all]
    func label(_ data: DataSet) -> String {
        switch self {
        case .attendance: return "Attendance"
        case .food: return "Food"
        case .creatine(let id): return "Creatine · " + data.profile(id).displayName
        case .all: return "All modules"
        }
    }
}
@MainActor
struct SettingsView: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var scope = ClearScope.attendance
    var body: some View {
        GlassAppearanceSettings()
        PreferencesView(settings: vm.data.settings).id("\(vm.data.settings.defaultTargetBP)-\(vm.data.settings.fixedPaisa)")
        Panel("Personal intake goals") {
            ForEach(PersonID.allCases) { who in
                let p = vm.data.profile(who)
                GoalRow(profile: p).id("\(who.rawValue)/\(p.goalMg ?? -1)/\(p.displayName)")
            }
        }
        Panel("Backups") {
            Text("Export attendance, food and creatine here. STYLE X profile backups are available in the STYLE X dashboard.").foregroundColor(Ink.dim)
            HStack {
                Button("Export JSON…", action: exportFile)
                Button("Import JSON…", action: importFile)
                Button("Show safety backups") {
                    do {
                        let dir = try LocalStore.folder().appendingPathComponent("Safety Backups")
                        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                        NSWorkspace.shared.open(dir)
                    } catch { vm.showError(error) }
                }
            }
        }
        Panel("Clear saved records") {
            HStack {
                SquareMenu(title: "Scope", values: ClearScope.options, selection: $scope) { $0.label(vm.data) }.frame(maxWidth: 340)
                Spacer()
                Button("Clear selected data…", action: clear)
            }
        }
        Panel("About ClassPilot Pro") {
            Text("Version 1.0 · Backup format 4")
            Text("Records stay on this Mac. JSON backups contain personal data in plain text. Food totals use per-meal recorded spend. Prepaid mess fees and account settlements are outside this ledger.").foregroundColor(Ink.dim)
        }
    }
    func exportFile() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "ClassPilot-\(vm.today).json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { try Backups.encode(vm.data).write(to: url, options: .atomic); vm.toast("Backup exported") }
        catch { vm.showError(error) }
    }
    func importFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false; panel.canChooseDirectories = false; panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { vm.editor = .restore(try Backups.decode(Data(contentsOf: url))) }
        catch let error as DecodingError { vm.showError(InputError(decodeMessage(error))) }
        catch { vm.showError(error) }
    }
    func clear() {
        guard confirm("Clear \(scope.label(vm.data))?", "The selected records will be removed. Clearing a creatine profile also clears its goal. All modules also resets workspace preferences. A JSON safety copy will be saved first.", action: "Clear data") else { return }
        vm.perform("Selected data cleared · safety backup saved") { data in
            _ = try LocalStore.safetyCopy(data)
            switch scope {
            case .attendance: data.courses = []
            case .food: data.meals = []
            case .all: data = DataSet()
            case .creatine(let who):
                data.intakes.removeAll { $0.personID == who }; data.skips.removeAll { $0.personID == who }
                if let i = data.profiles.firstIndex(where: { $0.id == who }) { data.profiles[i].goalMg = nil }
            }
        }
    }
}
func decodeMessage(_ e: DecodingError) -> String {
    let path: [CodingKey]
    let message: String
    switch e {
    case .keyNotFound(let k, let c): path = c.codingPath + [k]; message = "Missing field"
    case .typeMismatch(_, let c), .valueNotFound(_, let c), .dataCorrupted(let c): path = c.codingPath; message = c.debugDescription
    @unknown default: return e.localizedDescription
    }
    return (path.isEmpty ? "JSON" : path.map(\.stringValue).joined(separator: ".")) + " · " + message
}
@MainActor
struct PreferencesView: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var target: String
    @State private var format: String
    init(settings: Preferences) {
        _target = State(initialValue: Units.text(settings.defaultTargetBP, places: 2))
        _format = State(initialValue: settings.fixedPaisa ? "Rs 100.00" : "Rs 100")
    }
    var body: some View {
        Panel("Workspace preferences") {
            Field(label: "Default target for new courses (%)", text: $target)
            Segment(values: ["Rs 100","Rs 100.00"], selection: $format) { $0 }
            Button("Save preferences") {
                vm.perform("Preferences saved") { data in
                    data.settings.defaultTargetBP = try Units.parse(target, places: 2, label: "Default target")
                    data.settings.fixedPaisa = format == "Rs 100.00"
                }
            }
        }
    }
}
@MainActor
struct GoalRow: View {
    @EnvironmentObject var vm: WorkspaceModel
    let profile: Profile
    @State private var grams: String
    init(profile: Profile) {
        self.profile = profile; _grams = State(initialValue: profile.goalMg.map { Units.text($0, places: 3) } ?? "")
    }
    var body: some View {
        HStack(alignment: .bottom) {
            Field(label: "\(profile.displayName) · optional daily goal (g)", text: $grams, hint: "Not set")
            Button("Save goal") {
                do {
                    let mg: Int?
                    if grams.clean.isEmpty { mg = nil }
                    else { mg = try Units.parse(grams, places: 3, label: "Goal", allowZero: false) }
                    if let value = mg, value >= 50_000 && !confirm("Confirm personal goal", "Save \(Units.grams(value)) for \(profile.displayName)? Check the unit and decimal point.", action: "Save goal") { return }
                    try vm.update("Goal saved for \(profile.displayName)") { data in
                        guard let i = data.profiles.firstIndex(where: { $0.id == profile.id }) else { throw InputError("Profile missing.") }
                        data.profiles[i].goalMg = mg
                    }
                } catch { vm.showError(error) }
            }
        }
    }
}
