import SwiftUI

@MainActor enum LooksDiscipline {
    static func due(_ task: LooksTask, suite: Store, date: Date) -> Bool {
        guard let id=task.disciplineID, let source=suite.data.tasks.first(where:{$0.id==id}) else { return true }
        return source.weekend == SuiteDay.weekend(date)
    }
    static func done(_ task: LooksTask, data: LooksData, suite: Store, date: Date) -> Bool {
        guard let id=task.disciplineID else { return data.completed(task,on:date) }
        guard suite.ready, let source=suite.data.tasks.first(where:{$0.id==id}) else { return false }
        return suite.data.isDone(source,day:SuiteDay.key(date))
    }
}
@MainActor struct RoutineStudio: View {
    init(data: LooksData) { self.data=data }
    let data: LooksData
    @EnvironmentObject private var book: LooksSession
    @EnvironmentObject private var suite: Store
    @State private var date = Date()
    @State private var period = RoutinePeriod.morning
    @State private var editing: LooksTask?
    @State private var name = ""
    @State private var source = ""
    @State private var formPeriod = RoutinePeriod.morning
    var body: some View {
        Panel("Personal routine") {
            DatePicker("Checklist date",selection:$date,in:...Date(),displayedComponents:.date)
            Picker("Cadence",selection:$period) { ForEach(RoutinePeriod.allCases,id:\.self) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented)
            let tasks=data.tasks.filter { $0.period == period && LooksDiscipline.due($0,suite:suite,date:date) }
            Text("\(tasks.filter { LooksDiscipline.done($0,data:data,suite:suite,date:date) }.count) of \(tasks.count) complete").foregroundColor(Ink.dim)
            ForEach(tasks) { t in
                HStack {
                    let linked=t.disciplineID != nil
                    Toggle(t.title,isOn:Binding(get:{LooksDiscipline.done(t,data:data,suite:suite,date:date)},set:{done in toggle(t,done)}))
                        .disabled(data.paused || (linked && (!suite.ready || !suite.data.tasks.contains { $0.id==t.disciplineID })))
                    Spacer()
                    if linked { Text("DISCIPLINE X").font(.caption).foregroundColor(Ink.dim) }
                    Button("Edit") { editing=t; formPeriod=t.period; name=t.title; source=t.disciplineID ?? "" }
                }
            }
            if data.paused { Text("Tracking is paused. Resume from the LOOKS X dashboard.") }
        }
        Panel(editing == nil ? "Customize checklist" : "Edit routine task") {
            Field(label:"Task",text:$name,hint:"Add a personal routine")
            Picker("Task cadence",selection:$formPeriod) {
                ForEach(RoutinePeriod.allCases,id:\.self) { Text($0.rawValue).tag($0) }
            }.onChange(of:formPeriod) { v in if v == .weekly || v == .monthly { source="" } }
            if formPeriod == .morning || formPeriod == .evening {
                Picker("Completion source",selection:$source) {
                    Text("LOOKS X checklist").tag("")
                    ForEach(suite.ready ? suite.data.tasks.filter { $0.meal == nil } : []) { task in
                        Text(task.title+" · "+(task.weekend ? "weekend" : "weekday")).tag(task.id)
                    }
                }.onChange(of:source) { id in
                    if let target=suite.data.tasks.first(where:{$0.id==id}) { name=target.title }
                }
                Text("Link an existing Discipline task to share its check mark. The original schedule stays in Discipline.").font(.caption).foregroundColor(Ink.dim)
            }
            HStack {
                Button(editing == nil ? "Add task" : "Save changes") { save() }
                if let t=editing {
                    Button("Cancel") { reset() }
                    Button("Remove task") { if book.change({ $0.removeTask(t.id) }) { reset() } }
                }
            }
        }.onChange(of:period) { _ in reset() }
        Panel("Reminders") {
            DatePicker("Daily reminder",selection:Binding(get:{ Calendar.current.startOfDay(for:Date()).addingTimeInterval(Double(data.reminderMinute*60)) },
                set:{new in let c=Calendar.current.dateComponents([.hour,.minute],from:new); book.change { $0.reminderMinute=(c.hour ?? 8)*60+(c.minute ?? 0) } }),displayedComponents:.hourAndMinute)
            Toggle("Routine and replacement notifications",isOn:Binding(get:{data.reminderOn},set:{ on in
                if on { book.requestReminders() } else { book.change { $0.reminderOn=false } }
            }))
        }
    }
    private func toggle(_ task: LooksTask,_ done: Bool) {
        if let id=task.disciplineID {
            let key=SuiteDay.key(date)
            let ok=suite.change { d in try d.setLooksCompletion(id:id,day:key,done:done) }
            if !ok { book.message=suite.error }
        } else { book.change { try $0.setDone(task,date:date,done:done) } }
    }
    private func reset() { editing=nil; name=""; source=""; formPeriod=period }
    private func save() {
        let title=name.trimmingCharacters(in:.whitespacesAndNewlines)
        let id=editing?.id ?? UUID()
        var task=LooksTask(title,formPeriod,id:id)
        task.disciplineID=source.isEmpty ? nil : source
        if task.disciplineID == nil && suite.ready && suite.data.tasks.contains(where:{$0.title.caseInsensitiveCompare(title) == .orderedSame && $0.meal == nil}) {
            book.message="This task exists in Discipline. Choose its completion source to use the existing check mark."; return
        }
        if book.change({ d in
            if let i=d.tasks.firstIndex(where:{$0.id==id}) {
                if d.tasks[i].disciplineID != task.disciplineID || d.tasks[i].period != task.period { d.removeTask(id); d.tasks.append(task) }
                else { d.tasks[i]=task }
            } else { d.tasks.append(task) }
        }) { reset() }
    }
}
