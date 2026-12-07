import SwiftUI
import AppKit

struct DisciplineRoot: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var reminders: Reminders
    @State private var section = "Today"
    var body: some View {
        NavigationSplitView {
            VStack(alignment:.leading,spacing:20) {
                Label("DISCIPLINE X",systemImage:"circle.hexagongrid.fill").font(.headline).foregroundColor(.mintAccent).padding(.top,24)
                ForEach(["Today","Focus","Routine editor","Rank","Settings"],id:\.self) { item in
                    Button { section = item } label: { Label(item,systemImage:icon(item)).frame(maxWidth:.infinity,alignment:.leading).padding(11) }.buttonStyle(GlassNavigationStyle(selected: section == item, tint: .mintAccent)).accessibilityAddTraits(section == item ? .isSelected : [])
                }
                Spacer()
                Text("Small actions.\nA stronger future.").font(.callout).foregroundColor(.secondary)
                Text("VENTURA EDITION").font(.caption2).tracking(1.8).foregroundColor(.secondary)
            }.padding(16).lifeGlass(base: Ink.side, tint: .mintAccent, largeSurface: true).navigationSplitViewColumnWidth(210)
        } detail: {
            Group {
                switch section {
                case "Focus": FocusView()
                case "Routine editor": RoutineEditor()
                case "Rank": RankView()
                case "Settings": VStack(spacing:0) { SuiteSettings(); HStack { Button("Enable / refresh reminders") { reminders.enable(tasks:store.data.tasks) }; Button("Disable") { reminders.disable() }; Text(reminders.status).font(.caption).foregroundColor(.secondary) }.padding() }
                default: TodayView()
                }
            }
        }.tint(.mintAccent)
        .alert("Could not complete action",isPresented:Binding(get:{ store.error != nil },set:{ if !$0 { store.error = nil } })) { Button("OK") { store.error = nil } } message: { Text(store.error ?? "") }
        .onAppear { if UserDefaults.standard.bool(forKey:"routineReminders") { reminders.enable(tasks:store.data.tasks) } }
    }
    func icon(_ item: String) -> String { ["Today":"square.grid.2x2","Focus":"timer","Routine editor":"calendar","Rank":"seal","Settings":"slider.horizontal.3"][item]! }
}
struct TodayView: View {
    @EnvironmentObject var store: Store
    @State private var date = Date()
    var tasks: [RoutineTask] { store.data.tasks.filter { $0.weekend == SuiteDay.weekend(date) }.sorted { $0.start < $1.start } }
    var key: String { SuiteDay.key(date) }
    var done: Int { tasks.filter { store.data.isDone($0,day:key) }.count }
    var body: some View {
        Screen {
            HStack { PageTitle(eyebrow:SuiteDay.weekend(date) ? "Recovery day":"Training day",title:"Make room for what matters.",subtitle:"Your plan, one focused block at a time."); Spacer(); DatePicker("Day",selection:$date,in:...Date(),displayedComponents:.date).labelsHidden().frame(width:145) }
            HStack {
                SuiteMetric(title:"Routine",value:"\(done) / \(tasks.count)",detail:"Completed or meal logged")
                SuiteMetric(title:"Focus",value:"\(store.data.focus.filter { $0.day == key }.reduce(0) { $0 + $1.minutes }) min",detail:"Finished focus timers")
                SuiteMetric(title:"Personal rank",value:SuiteDay.rank(store.data.xp),detail:"\(store.data.xp) XP · shared across apps")
            }
            Text("Deep Focus slots are planning placeholders. Edit them to match your masjid; reserve extra time for wuzu, travel and Friday Jumu'ah.").font(.caption).foregroundColor(.secondary)
            SuitePanel {
                VStack(alignment:.leading,spacing:0) {
                    HStack { Text("Your timeline").font(.title3.bold()); Spacer(); Text(date.formatted(date:.abbreviated,time:.omitted)).foregroundColor(.secondary) }.padding(.bottom,16)
                    TimelineView(.periodic(from:.now,by:60)) { context in
                        LazyVStack(spacing:0) {
                            ForEach(tasks) { task in taskRow(task,now:context.date); Divider().padding(.leading,100) }
                        }
                    }
                }
            }
        }
    }
    func taskRow(_ task: RoutineTask,now: Date) -> some View {
        let loggedMeal = task.meal.map { meal in store.data.foodLogs.contains { $0.day == key && $0.meal == meal } } ?? false
        let active = key == SuiteDay.key(now) && SuiteDay.minute(now) >= task.start && SuiteDay.minute(now) < task.start+task.minutes
        return HStack(spacing:16) {
            VStack(alignment:.leading,spacing:4) { Text(SuiteDay.time(task.start)).font(.system(.body,design:.monospaced)); Text("\(task.minutes) min").font(.caption).foregroundColor(.secondary) }.frame(width:72,alignment:.leading)
            Rectangle().fill(active ? Color.mintAccent : Color.secondary.opacity(0.2)).frame(width:3,height:40).cornerRadius(0)
            VStack(alignment:.leading,spacing:4) { Text(task.title).fontWeight(active ? .bold:.medium); Text(task.detail).font(.caption).foregroundColor(.secondary); if loggedMeal { Text("Meal logged in Lift X · edit there to undo").font(.caption2).foregroundColor(.mintAccent) } }.frame(maxWidth:.infinity,alignment:.leading)
            Button { store.toggle(task,date:date) } label: { Image(systemName:store.data.isDone(task,day:key) ? "checkmark.circle.fill":"circle").font(.title2).foregroundColor(store.data.isDone(task,day:key) ? .mintAccent:.secondary) }.buttonStyle(.plain).disabled(loggedMeal).accessibilityLabel("Mark \(task.title) complete")
        }.padding(.vertical,12)
    }
}
struct FocusView: View {
    @EnvironmentObject var clock: FocusClock
    @State private var minutes = 25
    var body: some View {
        Screen {
            PageTitle(eyebrow:"Single task",title:"A quieter kind of progress.",subtitle:"Choose one task. Put your phone away. Begin.")
            SuitePanel {
                VStack(spacing:24) {
                    Image(systemName:"scope").font(.system(size:40)).foregroundColor(.mintAccent)
                    Text(clock.end == nil ? String(format:"%02d:00",minutes) : clock.label).font(.system(size:76,weight:.light,design:.rounded)).monospacedDigit()
                    Text(clock.end == nil ? "Ready when you are." : "Stay with this one task.").foregroundColor(.secondary)
                    Picker("Minutes",selection:$minutes) { ForEach([10,25,40,45,55],id:\.self) { Text("\($0) min").tag($0) } }.pickerStyle(.segmented).frame(width:400).disabled(clock.end != nil)
                    HStack { Button("Start focus") { clock.start(minutes) }.buttonStyle(SquareStyle(selected: true, color: .mintAccent)).disabled(clock.end != nil); Button("Confirm completed") { clock.confirmCompleted() }.disabled(clock.end == nil || clock.remaining != 0); Button("Cancel") { clock.cancel() }.disabled(clock.end == nil) }
                    Text("Only manually confirmed completed timers count once. Cancelling earns no focus minutes. A timer records elapsed time, not proof of attention. Enable notifications in Settings for the completion sound.").font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center).frame(maxWidth:520)
                }.padding(30).frame(maxWidth:.infinity)
            }
        }
    }
}
struct RoutineEditor: View {
    @EnvironmentObject var store: Store
    @State private var weekend = false
    @State private var editing: RoutineTask?
    var body: some View {
        Screen {
            PageTitle(eyebrow:"Your rhythm",title:"Shape the day.",subtitle:"Edit titles, times and durations. Changes apply to the selected weekday/rest-day template.")
            HStack { Picker("Template",selection:$weekend) { Text("Monday–Friday").tag(false); Text("Saturday–Sunday").tag(true) }.pickerStyle(.segmented).frame(width:330); Spacer(); Button("Add task") { editing = RoutineTask(id:UUID().uuidString,title:"New task",start:720,minutes:20,detail:"",weekend:weekend,category:"Life") } }
            SuitePanel { LazyVStack(alignment:.leading,spacing:14) { ForEach(store.data.tasks.filter { $0.weekend == weekend }.sorted { $0.start < $1.start }) { task in HStack { Text(SuiteDay.time(task.start)).monospacedDigit().foregroundColor(.secondary).frame(width:60); Text(task.title); Spacer(); Text("\(task.minutes) min").foregroundColor(.secondary); Button("Edit") { editing = task } }; Divider() } } }
            Text("Overlapping blocks are allowed for classes and prayer breaks; review the timeline after editing. Refresh notifications in Settings. Template edits also change how old routine checks are displayed.").font(.caption).foregroundColor(.secondary)
        }.sheet(item:$editing) { task in TaskEditor(task:task) }
    }
}
struct TaskEditor: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State var task: RoutineTask
    @State private var delete = false
    var body: some View {
        VStack(alignment:.leading,spacing:16) {
            Text("Edit routine block").font(.title2.bold())
            InlineError()
            TextField("Title",text:$task.title)
            HStack { Stepper("Hour: \(task.start/60)",value:Binding(get:{ task.start/60 },set:{ task.start = $0*60+task.start%60 }),in:0...23); Stepper("Minute: \(task.start%60)",value:Binding(get:{ task.start%60 },set:{ task.start = task.start/60*60+$0 }),in:0...59) }
            Stepper("Duration: \(task.minutes) minutes",value:$task.minutes,in:1...1440)
            TextField("Details",text:$task.detail)
            Toggle("Optional task (no routine XP)",isOn:$task.optional)
            HStack { Button("Delete",role:.destructive) { delete = true }; Spacer(); Button("Cancel") { dismiss() }; Button("Save") { if store.change({ data in data.tasks.removeAll { $0.id == task.id }; data.tasks.append(task) }) { dismiss() } }.buttonStyle(SquareStyle(selected: true, color: .mintAccent)).disabled(task.title.trimmingCharacters(in:.whitespaces).isEmpty) }
        }.textFieldStyle(.roundedBorder).padding(28).frame(width:520)
        .alert("Delete this template block?",isPresented:$delete) { Button("Delete",role:.destructive) { if store.change({ $0.tasks.removeAll { $0.id == task.id } }) { dismiss() } }; Button("Cancel",role:.cancel) {} } message: { Text("Historical completion IDs are kept, but this block will no longer appear or contribute routine XP.") }
    }
}
