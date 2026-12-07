import SwiftUI

@MainActor
struct ImportView: View {
    @EnvironmentObject var vm: WorkspaceModel
    let file: ImportFile
    @State private var mode = "Merge"
    init(file: ImportFile) { self.file = file }
    var body: some View {
        EditorShell("Preview backup · version \(file.version)", button: mode == "Merge" ? "Merge backup" : "Replace all…", save: apply) {
            Text(file.counts).font(.headline)
            if file.version < 3 {
                Text("Legacy eaten meals map to Mess. Skipped meals map to Not Applicable with Rs 0. Record IDs are preserved.")
            }
            if file.version == 4 {
                ForEach(file.data.profiles) { p in
                    let n = file.data.intakes.filter { $0.personID == p.id }.count
                    let skips = file.data.skips.filter { $0.personID == p.id }.count
                    Text("\(p.displayName) · \(n) doses · \(skips) skipped days · goal \(p.goalMg.map(Units.grams) ?? "not set")")
                }
            } else { Text("This older format contains no creatine history. Merge preserves both current profiles and their logs.").foregroundColor(Ink.mint) }
            Segment(values: ["Merge","Replace all"], selection: $mode) { $0 }
            if mode == "Merge" {
                Text("Incoming records update matching IDs. Other local records stay in place. A conflicting profile or daily state cancels the merge.")
            } else {
                Text("Replace removes all current records before restoring the backup.").foregroundColor(Ink.red)
                Text("Current workspace: \(vm.data.courses.count) courses, \(vm.data.meals.count) meals, \(vm.data.intakes.count) doses and \(vm.data.skips.count) skipped days.")
                ForEach(PersonID.allCases) { p in
                    Text("\(vm.data.profile(p).displayName) · \(vm.data.intakes.filter { $0.personID == p }.count) current doses will be replaced.")
                }
                if file.version < 4 { Text("Both creatine histories and goals will be cleared.").foregroundColor(Ink.amber) }
            }
            Text("A safety backup is saved before importing.").font(.caption).foregroundColor(Ink.dim)
        }
    }
    func apply() throws {
        let replace = mode == "Replace all"
        let result = try file.applied(to: vm.data, replace: replace)
        if replace && !confirm("Replace all three modules?", "This overwrites attendance, food records and both creatine profiles, including their goals and history. A safety backup will be saved first.", action: "Replace all") { throw UserCancelled() }
        _ = try LocalStore.safetyCopy(vm.data)
        try vm.update("Backup imported · safety copy saved") { $0 = result }
    }
}
