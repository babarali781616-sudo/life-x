import SwiftUI
import AppKit
import UniformTypeIdentifiers

@MainActor struct BodyLab: View {
    init(current: StyleSnapshot) { self.current=current }
    let current: StyleSnapshot
    @EnvironmentObject private var session: StyleProfileSession
    @EnvironmentObject private var vm: WorkspaceModel
    @State private var shape = BodyContour.trapezoid
    @State private var selected = StyleQuantity.chest
    @State private var unit = LengthUnit.cm
    @State private var input = ""
    private var p: StyleProfile { current.profile }
    private func refreshInput() { input = p[selected].map { String(format:"%.3f",unit.fromCM($0)) } ?? "" }
    private func save(_ modify: (inout StyleProfile)throws -> Void) {
        do { var updated=p; try modify(&updated); try session.save(updated,replacing:current.revision); vm.toast("Body profile saved") }
        catch { vm.showError(error) }
    }
    var body: some View {
        let reading = BodyReading.assess(p)
        Panel("Body shape analysis") {
            Text("\(p.fitShape) · \(p.automaticShape != false && reading.contour != nil ? "measurement estimate" : "manual profile, subject to confirmation")").font(.title2)
            Text(reading.explanation)
            if let estimated = reading.contour {
                Text("Measurement suggestion · "+estimated.rawValue).foregroundColor(Ink.mint)
                Button("Use measurement-based updates") { save { $0.automaticShape = true } }
            }
            Text(p.fitGuidance)
        }
        Panel("Compare proportions") {
            Picker("Silhouette",selection:$shape) { ForEach(BodyContour.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            ReferencePlate(plate:.body(shape.rawValue,selected.rawValue),caption:"\(shape.rawValue) · \(selected.label)")
            Text(shape.guidance)
            Button("Use \(shape.rawValue) as my manual shape") { save { $0.bodyShape = shape.rawValue; $0.automaticShape = false } }
        }
        Panel("Measurement notebook") {
            HStack {
                Picker("Measurement",selection:$selected) { ForEach(StyleQuantity.measurements,id:\.self) { Text($0.rawValue == "legLength" ? "Inside leg" : $0.rawValue.capitalized).tag($0) } }
                Picker("Unit",selection:$unit) { ForEach(LengthUnit.allCases,id:\.self) { Text($0.rawValue).tag($0) } }.fixedSize()
            }
            Text(selected.instruction)
            Field(label:"Self-measured · \(unit.rawValue)",text:$input,hint:"Unmeasured")
            Button("Save measurement") {
                save { profile in
                    let s=input.trimmingCharacters(in:.whitespacesAndNewlines)
                    if s.isEmpty { profile[selected] = nil; return }
                    guard let value=Double(s.replacingOccurrences(of:",",with:".")) else { throw StyleProfileIssue("Enter a numerical measurement.") }
                    let cm=unit.toCM(value); try selected.validate(cm); profile[selected]=cm
                }
            }
        }
        Panel("Measurement history") {
            let history = p.measurementHistory ?? []
            if history.isEmpty { Text("Your first saved measurement change starts the history.").foregroundColor(Ink.dim) }
            ForEach(history.reversed()) { entry in
                VStack(alignment:.leading) {
                    Text(entry.date.formatted(date:.abbreviated,time:.shortened)).font(.headline)
                    Text(StyleQuantity.measurements.compactMap { key in entry.values[key.rawValue].map { "\(key.rawValue) \(unit.display($0))" } }.joined(separator:" · "))
                    Button("Remove entry") { save { $0.measurementHistory?.removeAll { $0.id == entry.id } } }
                }
            }
        }.onAppear { shape = BodyContour(rawValue:p.fitShape) ?? .trapezoid; refreshInput() }
        .onChange(of:selected) { _ in refreshInput() }.onChange(of:unit) { _ in refreshInput() }
        .onChange(of:current.revision) { _ in refreshInput() }
    }
}

@MainActor struct FitStudio: View {
    init(profile: StyleProfile) { self.profile=profile }
    let profile: StyleProfile
    @EnvironmentObject private var book: LooksSession
    @State private var family = FitFamily.shirts
    @State private var first = "Tailored fit"
    @State private var second = "Regular fit"
    @State private var focus = "Shoulder seam"
    @State private var weather = FitWeather.summer
    var body: some View {
        let items = FitLibrary.items(family), checks = FitLibrary.checkpoints(family)
        let a = items.first { $0.name == first } ?? items[0], b = items.first { $0.name == second } ?? items[1]
        Panel("Clothing fit guide") {
            Picker("Library",selection:$family) { ForEach(FitFamily.allCases,id:\.self) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented)
            LazyVGrid(columns:[GridItem(.adaptive(minimum:185))],alignment:.leading) {
                ForEach([true,false],id:\.self) { left in
                    let item = left ? a : b
                    VStack(alignment:.leading,spacing:8) {
                        StyleChoice(label:left ? "First cut" : "Compare with",choices:items.map(\.name),value:left ? $first : $second)
                        ReferencePlate(plate:.fit(family,item,focus),caption:item.name)
                        Text(item.note).font(.callout)
                    }.padding(10)
                }
            }
            StyleChoice(label:"Inspect fit",choices:checks.map { $0.0 },value:$focus)
            Text(checks.first(where:{$0.0 == focus})?.1 ?? checks[0].1)
        }
        Panel("Fit for \(profile.name)") {
            Text(profile.fitGuidance)
            Picker("Conditions",selection:$weather) { ForEach(FitWeather.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            Text(weather.advice)
            let suggested = FitLibrary.suggested(family,profile:profile,weather:weather)
            Button("Compare suggested cut · "+suggested) { first=suggested; if first==second { second=items.first(where:{$0.name != first})?.name ?? second } }
            Button("Save \(a.name) to fit history") { book.change { $0.record(.fit,"\(a.name) · \(weather.rawValue) · \(focus). \(profile.fitGuidance)") } }
                .disabled(book.state?.data.paused != false)
        }.onChange(of:family) { f in
            let list=FitLibrary.items(f); first=list[0].name; second=list[1].name; focus=FitLibrary.checkpoints(f)[0].0
        }
    }
}

@MainActor struct TailorStudio: View {
    init(profile: StyleProfile, cards: [TailorCard]) { self.profile=profile; self.cards=cards }
    let profile: StyleProfile
    let cards: [TailorCard]
    @EnvironmentObject private var book: LooksSession
    @EnvironmentObject private var vm: WorkspaceModel
    @State private var garment = TailorGarment.shirt
    @State private var unit = LengthUnit.cm
    @State private var fields: [String:String] = [:]
    @State private var result: TailorCard?
    private func generate() {
        do {
            var numbers: [String:Double] = [:]
            for key in garment.fields {
                let raw=(fields[key] ?? "").trimmingCharacters(in:.whitespaces)
                if raw.isEmpty { continue }
                guard let n=Double(raw.replacingOccurrences(of:",",with:".")) else { throw StyleProfileIssue("Check \(key).") }
                numbers[key]=unit.toCM(n)
            }
            result=try TailorRules.card(garment,profile:profile,numbers:numbers,unit:unit)
        } catch { vm.showError(error) }
    }
    var body: some View {
        Panel("Tailor assistant · درزی") {
            Picker("Garment",selection:$garment) { ForEach(TailorGarment.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            Picker("Finished garment unit",selection:$unit) { ForEach(LengthUnit.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            Text("Measure the finished garment. Double flat half-widths for girths. Shoulders are across-back width; sleeve and inseam are lengths.")
            LazyVGrid(columns:[GridItem(.adaptive(minimum:165))],spacing:10) {
                ForEach(garment.fields,id:\.self) { key in
                    Field(label:key+" ("+unit.rawValue+")",text:Binding(get:{fields[key] ?? ""},set:{fields[key]=$0; result=nil}),hint:"Unmeasured")
                }
            }
            Button("Generate bilingual card",action:generate)
        }.onChange(of:garment) { _ in fields=[:]; result=nil }
        .onChange(of:unit) { new in
            let prior: LengthUnit = new == .cm ? .inch : .cm
            for (k,v) in fields { if let n=Double(v.replacingOccurrences(of:",",with:".")) { fields[k]=String(format:"%.4f",new.fromCM(prior.toCM(n))) } }
            result=nil
        }.onChange(of:profile) { _ in result=nil }
        if let card = result {
            Panel("Fitting card") {
                Text(card.text).textSelection(.enabled)
                HStack {
                    Button("Save card") { book.change { $0.cards.append(card) } }.disabled(cards.contains { $0.id == card.id })
                    Button("Copy") { copyStyleText(card.text) }
                    Button("Export…") { export(card) }
                    Button("Print / PDF…") { Self.printCard(card) }
                }
            }
        }
        if !cards.isEmpty {
            Panel("Saved cards") {
                ForEach(cards.reversed()) { card in
                    HStack {
                        Button("\(card.garment.rawValue) · \(card.date.formatted(date:.abbreviated,time:.shortened))") { result=card }
                        Spacer()
                        Button("Delete") { book.change { $0.cards.removeAll { $0.id == card.id } }; if result?.id == card.id { result=nil } }
                    }
                }
            }
        }
    }
    private func export(_ card: TailorCard) {
        let p=NSSavePanel(); p.allowedContentTypes=[.plainText]; p.nameFieldStringValue="Tailor card.txt"
        guard p.runModal() == .OK, let url=p.url else { return }
        do { try card.text.write(to:url,atomically:true,encoding:.utf8) } catch { vm.showError(error) }
    }
    static func printCard(_ card: TailorCard) {
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.horizontalPagination = .fit; info.verticalPagination = .automatic
        let width = max(260,info.paperSize.width-info.leftMargin-info.rightMargin)
        let v=NSTextView(frame:NSRect(x:0,y:0,width:width,height:100))
        v.string=card.text; v.font = .systemFont(ofSize:11); v.textColor = .black; v.backgroundColor = .white
        v.textContainer?.containerSize = NSSize(width:width,height:CGFloat.greatestFiniteMagnitude)
        if let c=v.textContainer, let lm=v.layoutManager { lm.ensureLayout(for:c); v.setFrameSize(NSSize(width:width,height:ceil(lm.usedRect(for:c).height)+20)) }
        NSPrintOperation(view:v,printInfo:info).run()
    }
}
