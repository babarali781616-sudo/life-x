import SwiftUI

@MainActor struct SkinStudio: View {
    init(profile: StyleProfile, data: LooksData) { self.profile=profile; self.data=data }
    let profile: StyleProfile
    let data: LooksData
    @EnvironmentObject private var book: LooksSession
    @EnvironmentObject private var profiles: StyleProfileSession
    @EnvironmentObject private var vm: WorkspaceModel
    @State private var notes: [String:String] = [:]
    @State private var weather = FitWeather.summer
    @State private var shop = false
    static let keys = ["Tanning","Hydration","Oiliness","Dryness","Dark circles","Sun exposure","Product sensitivities"]
    var body: some View {
        Panel("Skin and complexion") {
            Text("Current · "+profile.complexion+"     Natural · "+(profile.skinTone.isEmpty ? "Undetermined" : profile.skinTone))
            Text("Undertone · "+(profile.undertone.isEmpty ? "Undetermined" : profile.undertone))
            Button("Edit complexion profile") { if let s=profiles.snapshot { vm.editor = .style(s,restored:nil) } }
            Text("Personal concerns · "+data.concerns)
            LazyVGrid(columns:[GridItem(.adaptive(minimum:180))],spacing:10) {
                ForEach(Self.keys,id:\.self) { key in Field(label:key,text:Binding(get:{notes[key] ?? ""},set:{notes[key]=$0}),hint:"Your observation") }
            }
            Button("Save observations") {
                book.change { d in
                    d.skinNotes=notes
                    d.record(.skin,Self.keys.compactMap { k in notes[k].flatMap { $0.isEmpty ? nil : k+" · "+$0 } }.joined(separator:"\n"))
                }
            }.disabled(data.paused || notes==data.skinNotes)
        }.onAppear { notes=data.skinNotes }
        Panel("Morning and evening") {
            Text("Morning · Gently cleanse or rinse, moisturize as comfortable and use a broad-spectrum sunscreen according to its label. Shade and a hat help outdoors.")
            Text("Evening · Gently remove sunscreen and sweat, then use a moisturizer you tolerate. Record irritation and stop a product that causes it.")
            Picker("Season",selection:$weather) { ForEach(FitWeather.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            Text(seasonal)
        }
        Panel("Skincare shelf") {
            Text("Use your own PKR quotes. Start with the basics you already tolerate.")
            ForEach(data.supplies.filter { $0.kind == .skin && $0.owned }) { item in
                HStack { Text(item.name); Spacer(); Button("Log use · \(item.uses)") { book.logUse(item) }.disabled(data.paused) }
            }
            Button("Manage products and budget") { shop=true }
        }.sheet(isPresented:$shop) { VStack(alignment:.trailing) {
            Button("Done") { shop=false }.keyboardShortcut(.cancelAction).padding([.top,.trailing])
            ScrollView { ShoppingStudio(data:book.state?.data ?? data,initialKind:.skin).padding() }
        }.frame(width:540,height:560) }
    }
    private var seasonal: String {
        switch weather {
        case .summer: return "Hot days · Choose light layers of moisturizer if comfortable. Reapply sunscreen as directed after sweating."
        case .monsoon: return "Monsoon · Let skin dry after rain or sweat; a light moisturizer may feel more comfortable."
        case .mild: return "Mild winter · Adjust moisturizer if skin feels tight, and continue sun protection outdoors."
        case .cold: return "Cold winter · Prefer gentle cleansing and a richer moisturizer if needed. Avoid very hot washing."
        case .shoulder: return "Spring and autumn · Adjust one product at a time as dryness or heat changes."
        }
    }
}

@MainActor struct PostureStudio: View {
    init(profile: StyleProfile, data: LooksData) { self.profile=profile; self.data=data }
    let profile: StyleProfile
    let data: LooksData
    @EnvironmentObject private var book: LooksSession
    @EnvironmentObject private var suite: Store
    @EnvironmentObject private var logs: RehearsalLogs
    @EnvironmentObject private var vm: WorkspaceModel
    @State private var habit = "Upright at the desk"
    @State private var recovery = ""
    @State private var sleep = ""
    var body: some View {
        Panel("Physique and posture") {
            Text(profile.fitGuidance)
            Text("Profile weight · "+(profile[.weight].map {"\($0.formatted()) kg"} ?? "Unmeasured")+"     Goal · "+(profile[.goal].map {"\($0.formatted()) kg"} ?? "Not set"))
            if let last=profile.measurementHistory?.last { Text("Latest measurement entry · "+last.date.formatted(date:.abbreviated,time:.omitted)) }
            StyleChoice(label:"Practice",choices:["Upright at the desk","Shoulder positioning","Mobility break","Walking posture"],value:$habit)
            Text(["Upright at the desk":"Support the feet and vary positions between lectures. Aim for comfort rather than a rigid pose.",
                  "Shoulder positioning":"Let the shoulders settle naturally; avoid holding them pulled back all day.",
                  "Mobility break":"Between study blocks, stand and move gently within a comfortable range.",
                  "Walking posture":"Look ahead, let arms swing and use a comfortable stride."][habit] ?? "")
            Button("Keep this posture habit") { book.change { $0.selected["posture"]=habit; $0.record(.posture,habit) } }
        }
        Panel("LIFT X and recovery") {
            if suite.ready {
                let latest=suite.data.latestLooksWorkout
                Text("Last completed session · "+(latest.map {$0.name+" · "+$0.day} ?? "No logged session"))
                Text("Latest logged weight · "+(suite.data.latestLooksWeight.map {"\($0.kg.formatted()) kg · \($0.day)"} ?? "No entry"))
                Text("Last planned recovery logged · "+(suite.data.restDays.max() ?? "No entry"))
                Button("Open LIFT X") { vm.go(.lift) }
            } else { Text("LIFT X is unavailable in this rehearsal. Your STYLE X profile remains available.") }
            let key=logs.key(Date())
            if let minutes=logs.journal.checks[key]?.sleepMinutes { Text("LIFE X sleep check-in today · \(minutes) min") }
            Field(label:"Sleep, hours (optional)",text:$sleep,hint:"Last night")
            Field(label:"Recovery note",text:$recovery,hint:"How you felt today")
            Button("Log sleep and recovery") {
                let n=Double(sleep)
                guard sleep.isEmpty || n.map({$0.isFinite && (0...24).contains($0)}) == true else { book.message="Enter 0–24 hours or leave sleep blank."; return }
                if book.change({ $0.record(.posture,[n.map {"Sleep \($0.formatted()) h"} ?? "",recovery].filter{!$0.isEmpty}.joined(separator:" · ")) }) { sleep=""; recovery="" }
            }.disabled(data.paused || (sleep.isEmpty && recovery.isEmpty))
        }
    }
}

@MainActor struct HygieneStudio: View {
    init(data: LooksData) { self.data=data }
    let data: LooksData
    @EnvironmentObject private var book: LooksSession
    @State private var selected = "Oral hygiene"
    @State private var cadence = RoutinePeriod.morning
    var body: some View {
        Panel("Hygiene and grooming") {
            StyleChoice(label:"Habit",choices:LooksLibrary.hygiene.map{$0.0},value:$selected)
            Text(LooksLibrary.hygiene.first(where:{$0.0==selected})?.1 ?? "")
            ReferencePlate(plate:.grooming(selected),caption:selected)
            Picker("Routine",selection:$cadence) { ForEach(RoutinePeriod.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            let exists=data.tasks.contains { $0.period==cadence && $0.title.caseInsensitiveCompare(selected) == .orderedSame }
            Button(exists ? "Already in this checklist" : "Add to checklist") {
                book.change { $0.tasks.append(LooksTask(selected,cadence)); $0.selected["hygiene"]=selected }
            }.disabled(exists)
            Button("Log grooming habit") { book.change { $0.selected["hygiene"]=selected; $0.record(.hygiene,selected) } }.disabled(data.paused)
        }
    }
}

@MainActor struct FragranceStudio: View {
    init(data: LooksData) { self.data=data }
    let data: LooksData
    @EnvironmentObject private var book: LooksSession
    @State private var occasion = "University"
    @State private var shop = false
    var body: some View {
        Panel("Fragrance guide") {
            StyleChoice(label:"Occasion",choices:LooksLibrary.fragrance.map{$0.0},value:$occasion)
            let row=LooksLibrary.fragrance.first {$0.0==occasion} ?? LooksLibrary.fragrance[0]
            Text(row.1).font(.title3); Text(row.2)
            Text("Student budget · Compare the cost per ml from your own quotes; sample first before choosing a bottle.")
            Button("Save fragrance preference") { book.change { $0.selected["fragrance"]=row.0+" · "+row.1 } }
            if let saved=data.selected["fragrance"] { Text("Saved · "+saved).foregroundColor(Ink.dim) }
        }
        Panel("Fragrance inventory") {
            ForEach(data.supplies.filter { $0.kind == .fragrance && $0.owned }) { item in
                HStack { Text(item.name); Spacer(); Button("Log use · \(item.uses)") { book.logUse(item) }.disabled(data.paused) }
            }
            Button("Manage fragrance inventory") { shop=true }
        }.sheet(isPresented:$shop) { VStack(alignment:.trailing) {
            Button("Done") { shop=false }.keyboardShortcut(.cancelAction).padding([.top,.trailing])
            ScrollView { ShoppingStudio(data:book.state?.data ?? data,initialKind:.fragrance).padding() }
        }.frame(width:540,height:560) }
    }
}
