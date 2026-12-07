import SwiftUI
import AppKit

@MainActor struct ProgressStudio: View {
    init(data: LooksData) { self.data=data }
    let data: LooksData
    @EnvironmentObject private var book: LooksSession
    @State private var kind = LookLogKind.grooming
    @State private var date = Date()
    @State private var note = ""
    @State private var angle = "Front"
    @State private var pending: Data?
    @State private var left: UUID?
    @State private var right: UUID?
    @State private var limit = 20
    @State private var filter = "All"
    private var sorted: [LookLog] { data.entries.sorted { $0.date > $1.date } }
    var body: some View {
        Panel("Private progress journal") {
            DatePicker("Entry date",selection:$date,in:...Date(),displayedComponents:.date)
            Picker("Entry type",selection:$kind) { ForEach(LookLogKind.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            Field(label:"Note or milestone",text:$note)
            HStack {
                Button(pending == nil ? "Attach private photo…" : "Replace photo…") {
                    do { if let picked=try LocalLookImage.pick() { pending=picked } } catch { book.message=error.localizedDescription }
                }
                if pending != nil { Button("Remove attachment") { pending=nil } }
            }
            if pending != nil { StyleChoice(label:"Reference view",choices:["Front","Side","Back","Detail"],value:$angle) }
            Text("A reduced copy is stored locally after saving. The original stays in its folder.").font(.caption).foregroundColor(Ink.dim)
            Button("Save entry") {
                let photo=pending.map { (UUID(),$0) }
                let e=LookLog(date:date,kind:kind,note:note.trimmingCharacters(in:.whitespacesAndNewlines),photoView:photo == nil ? nil : angle,photoID:photo?.0)
                if book.change(image:photo,{ $0.entries.append(e) }) { note=""; pending=nil }
            }.disabled(data.paused || (pending == nil && (note.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty || kind == .photo)))
            if data.paused { Text("Resume tracking from the dashboard to add an entry.") }
        }
        if !data.entries.isEmpty {
            Panel("Compare entries") {
                LazyVGrid(columns:[GridItem(.adaptive(minimum:190))]) {
                    comparison("Earlier",id:$left)
                    comparison("Later",id:$right)
                }
            }
        }
        Panel("History") {
            StyleChoice(label:"Filter",choices:["All"]+LookLogKind.allCases.map(\.rawValue),value:$filter)
            let rows=sorted.filter { filter == "All" || $0.kind.rawValue == filter }
            if rows.isEmpty { Text("No entries in this view.") }
            ForEach(rows.prefix(limit)) { e in
                HStack {
                    VStack(alignment:.leading) {
                        Text("\(e.kind.rawValue) · \(e.date.formatted(date:.abbreviated,time:.omitted))").font(.headline)
                        if let view=e.photoView { Label(view+" photo",systemImage:"photo") }
                        if !e.note.isEmpty { Text(e.note) }
                    }
                    Spacer()
                    Menu("Compare") {
                        Button("Use as earlier entry") { left=e.id }
                        Button("Use as later entry") { right=e.id }
                    }
                    Button("Delete") {
                        if confirm("Delete this entry?", "Remove the note and its stored photo from this notebook?", action:"Delete") {
                            book.change { $0.entries.removeAll { $0.id==e.id } }
                            if left == e.id { left=nil }; if right == e.id { right=nil }
                        }
                    }
                }
            }
            if rows.count > limit { Button("Show 20 more") { limit+=20 } }
        }
    }
    private func comparison(_ title: String,id: Binding<UUID?>) -> some View {
        VStack(alignment:.leading) {
            Text(title).font(.headline)
            if id.wrappedValue == nil { Text("Choose an entry using Compare in History.").font(.caption).foregroundColor(Ink.dim) }
            if let e=data.entries.first(where:{$0.id==id.wrappedValue}) {
                Text(e.date.formatted(date:.abbreviated,time:.shortened)).font(.caption)
                if let pid=e.photoID, let img=book.picture(pid) {
                    Image(nsImage:img).resizable().scaledToFit().frame(maxHeight:200).accessibilityLabel((e.photoView ?? "Progress")+" photo")
                }
                Text(e.note).font(.callout)
            }
        }
    }
}

@MainActor struct ShoppingStudio: View {
    init(data: LooksData, initialKind: SupplyKind = .skin) { self.data=data; self.initialKind=initialKind }
    let data: LooksData
    var initialKind: SupplyKind = .skin
    @EnvironmentObject private var book: LooksSession
    @State private var draft = LookSupply(name:"",kind:.skin)
    @State private var price = ""
    @State private var budget = ""
    @State private var list = "All"
    private func amount(_ value: String) throws -> Double? {
        let s=value.trimmingCharacters(in:.whitespacesAndNewlines)
        if s.isEmpty { return nil }
        guard let n=Double(s), n.isFinite, n>=0 else { throw StyleProfileIssue("Enter a nonnegative PKR amount or leave it blank.") }; return n
    }
    private func reset() { draft=LookSupply(name:"",kind:initialKind); price="" }
    var body: some View {
        Panel("Shopping and maintenance") {
            let wish=data.supplies.filter { !$0.owned }
            let total=wish.compactMap(\.pricePKR).reduce(0,+)
            Text("Planned · Rs \(total.formatted())\(wish.contains { $0.pricePKR == nil } ? " plus unpriced items" : "")").font(.headline)
            if let limit=data.spendingLimit { Text("Budget · Rs \(limit.formatted()) · \(total <= limit ? "within entered budget" : "above entered budget")") }
            Field(label:"Student budget (PKR)",text:$budget,hint:"Your own limit")
            Button("Save budget") { do { let n=try amount(budget); book.change { $0.spendingLimit=n } } catch { book.message=error.localizedDescription } }
        }
        Panel("Item details") {
            Field(label:"Item or alteration",text:$draft.name)
            Picker("Category",selection:$draft.kind) { ForEach(SupplyKind.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
            StyleChoice(label:"Priority",choices:["High","Normal","Low"],value:$draft.priority)
            Toggle("In my inventory",isOn:$draft.owned)
            Field(label:"My price or quote (PKR)",text:$price,hint:"Unknown")
            Toggle("Replacement or maintenance date",isOn:Binding(get:{draft.replaceOn != nil},set:{draft.replaceOn=$0 ? Date() : nil}))
            if draft.replaceOn != nil { DatePicker("Due date",selection:Binding(get:{draft.replaceOn ?? Date()},set:{draft.replaceOn=$0}),displayedComponents:.date) }
            HStack {
                Button("Save item") {
                    do {
                        draft.pricePKR=try amount(price)
                        if book.change({ d in
                            if let i=d.supplies.firstIndex(where:{$0.id==draft.id}) {
                                var updated=draft
                                updated.uses=d.supplies[i].uses; updated.lastUse=d.supplies[i].lastUse
                                d.supplies[i]=updated
                            } else { d.supplies.append(draft) }
                        }) { reset() }
                    } catch { book.message=error.localizedDescription }
                }.disabled(draft.name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
                Button("Clear form",action:reset)
            }
        }
        Panel("Inventory and shopping list") {
            StyleChoice(label:"Show",choices:["All","Planned","Owned","Due"],value:$list)
            let supplies=data.supplies.filter { item in
                switch list { case "Owned": return item.owned; case "Planned": return !item.owned
                case "Due": return item.replaceOn.map { Calendar.current.startOfDay(for:$0) <= Calendar.current.startOfDay(for:Date()) } ?? false
                default: return true }
            }.sorted { rank($0.priority) < rank($1.priority) }
            if supplies.isEmpty { Text("No items in this view.") }
            ForEach(supplies) { item in
                VStack(alignment:.leading,spacing:5) {
                    Text(item.name+" · "+item.kind.rawValue).font(.headline)
                    Text([item.priority,item.owned ? "Owned" : "Planned",item.pricePKR.map {"Rs "+$0.formatted()} ?? "Unpriced",
                          item.replaceOn.map {"Due "+$0.formatted(date:.abbreviated,time:.omitted)} ?? ""].filter{!$0.isEmpty}.joined(separator:" · "))
                    if item.owned { Text("Uses · \(item.uses)" + (item.lastUse.map {" · last "+$0.formatted(date:.abbreviated,time:.omitted)} ?? "")) }
                    HStack {
                        Button("Edit") { draft=item; price=item.pricePKR.map { String($0) } ?? "" }
                        if item.owned { Button("Log use") { book.logUse(item) }.disabled(data.paused) }
                        Button("Delete") { if book.change({ $0.supplies.removeAll { $0.id==item.id } }), draft.id==item.id { reset() } }
                    }
                }
            }
        }.onAppear { reset(); budget=data.spendingLimit.map { String($0) } ?? "" }
    }
    private func rank(_ priority: String) -> Int { ["High","Normal","Low"].firstIndex(of:priority) ?? 3 }
}
extension LooksSession {
    func logUse(_ item: LookSupply) {
        change { d in
            guard !d.paused, let i=d.supplies.firstIndex(where:{$0.id==item.id && $0.owned}) else { throw StyleProfileIssue("This item is unavailable for usage tracking.") }
            d.supplies[i].lastUse=Date(); d.supplies[i].uses+=1
            d.record(item.kind == .skin ? .skin : item.kind == .fragrance ? .fragrance : .grooming,"Used "+item.name)
        }
    }
}
