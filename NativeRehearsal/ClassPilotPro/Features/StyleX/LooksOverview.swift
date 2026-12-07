import SwiftUI

@MainActor struct LooksOverview: View {
    init(profile: StyleProfile, data: LooksData, route: Binding<LooksRoom>) { self.profile=profile; self.data=data; _route=route }
    let profile: StyleProfile
    let data: LooksData
    @Binding var route: LooksRoom
    @EnvironmentObject private var book: LooksSession
    @EnvironmentObject private var suite: Store
    @EnvironmentObject private var vm: WorkspaceModel
    @EnvironmentObject private var profiles: StyleProfileSession
    @State private var editing = false
    var body: some View {
        Panel("Personal appearance") {
            Text(profile.name).font(.system(size:32,weight:.medium,design:.serif))
            Text(data.desired)
            Text(data.lifestyle+" · "+data.budget).font(.callout).foregroundColor(Ink.dim)
            let goals=data.priorities.joined(separator:" · ")
            Text(goals.isEmpty ? "Choose the areas you want to focus on." : "Priorities · "+goals)
            Button("Edit appearance profile and priorities") { editing=true }
        }
        Panel("Today and progress") {
            let due=data.tasks.filter { [.morning,.evening].contains($0.period) && LooksDiscipline.due($0,suite:suite,date:Date()) }
            let done=due.filter { LooksDiscipline.done($0,data:data,suite:suite,date:Date()) }.count
            Text("\(done) of \(due.count) daily actions · \(data.entries.count) journal entries · \(data.entries.filter { $0.kind == .milestone }.count) milestones")
            ProgressView(value:Double(done),total:Double(max(1,due.count)))
            HStack { Button("Open routine") { route = .routine }; Button("View journal") { route = .journal } }
            Toggle("Pause routine and journal tracking",isOn:Binding(get:{data.paused},set:{ v in book.change { $0.paused=v } }))
        }
        Panel("Style and care") {
            let rows:[(String,String,LooksRoom)] = [
                ("Face",profile.faceShape+(profile.reassessFace ? " · provisional" : ""),.face),
                ("Hairstyle",data.selected[LooksRoom.hair.rawValue] ?? "Choose a style",.hair),
                ("Beard",data.selected[LooksRoom.beard.rawValue] ?? "Choose a style",.beard),
                ("Complexion",profile.complexion+" · undertone "+(profile.undertone.isEmpty ? "undetermined" : profile.undertone),.skin),
                ("Eyewear",data.selected[LooksRoom.frames.rawValue] ?? "Compare frames",.frames),
                ("Body and posture",profile.fitShape+" · "+(data.selected["posture"] ?? "Choose a habit"),.physique),
                ("Grooming and hygiene",data.selected["hygiene"] ?? "Review personal habits",.hygiene),
                ("Wardrobe",profile.styles.isEmpty ? "No styles selected" : profile.styles.joined(separator:", "),.journal)]
            ForEach(rows.indices,id:\.self) { i in
                HStack { Text(rows[i].0).foregroundColor(Ink.dim); Spacer(); Button(rows[i].1) {
                    if rows[i].0 == "Wardrobe", let s=profiles.snapshot { vm.editor = .style(s,restored:nil) }
                    else { route=rows[i].2 }
                } }
            }
        }
        Panel("Confidence and presentation") {
            DisclosureGroup("Practice for campus and professional settings") {
                ForEach(LooksLibrary.confidence.indices,id:\.self) { i in
                    VStack(alignment:.leading) { Text(LooksLibrary.confidence[i].0).font(.headline); Text(LooksLibrary.confidence[i].1) }.padding(.vertical,3)
                }
            }
        }
        Panel("Private data") {
            Text("LOOKS X backups include your journal photos, routines, settings, shopping list and saved tailor cards. The Profile page has a separate backup for body measurements and their history.")
            HStack {
                Button("Export LOOKS X…") { book.backup(restore:false) }
                Button("Restore LOOKS X…") { book.backup(restore:true) }
            }.disabled(book.busy)
            if book.busy { ProgressView("Processing local backup…") }
            Button("Erase LOOKS X notebook…") {
                if confirm("Erase this notebook?", "Permanently erase its local photos, history, inventory and preferences and reset its routines? Separate exports and linked Discipline tasks are retained.",action:"Erase notebook") {
                    book.change { $0=LooksData() }
                }
            }.disabled(book.busy)
            Button("Erase saved STYLE X profile and measurements…") {
                if confirm("Erase the saved profile?", "Erase the saved profile, previous revision and all measurement history? The original starting profile will appear again. Exported copies remain under your control.",action:"Erase saved profile") {
                    do { try StyleProfileFile(root:StagePaths.root()).erase(revision:profiles.snapshot?.revision); profiles.reload() } catch { vm.showError(error) }
                }
            }
        }.sheet(isPresented:$editing) { LooksPersonalEditor(original:data) }
    }
}

@MainActor struct LooksPersonalEditor: View {
    @EnvironmentObject private var book: LooksSession
    @Environment(\.dismiss) private var dismiss
    @State private var draft: LooksData
    init(original: LooksData) { _draft=State(initialValue:original) }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            Text("Appearance profile").font(.title2)
            ScrollView {
                VStack(alignment:.leading,spacing:10) {
                    Field(label:"Lifestyle",text:$draft.lifestyle); Field(label:"Budget preference",text:$draft.budget)
                    Field(label:"Desired appearance",text:$draft.desired); Field(label:"Skin concerns",text:$draft.concerns)
                    Text("Priorities").font(.headline)
                    ForEach(["Clothing fit","Hair","Beard","Skin","Eyewear","Posture","Daily hygiene","Presentation"],id:\.self) { key in
                        Toggle(key,isOn:Binding(get:{draft.priorities.contains(key)},set:{ on in
                            draft.priorities.removeAll { $0==key }; if on { draft.priorities.append(key) }
                        }))
                    }
                }.padding(2)
            }
            HStack { Button("Cancel") { dismiss() }; Spacer(); Button("Save profile") {
                if book.change({ $0.lifestyle=draft.lifestyle; $0.budget=draft.budget; $0.desired=draft.desired; $0.concerns=draft.concerns; $0.priorities=draft.priorities }) { dismiss() }
            }.keyboardShortcut(.defaultAction) }
        }.padding(22).frame(width:465,height:520).background(GlassBackdrop())
    }
}
