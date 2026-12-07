import SwiftUI
import Foundation

@MainActor final class RehearsalLogs: ObservableObject {
    @Published private(set) var journal = LifeJournal()
    @Published var error: String?
    private var file: JournalFile?
    let calendar = CalendarPolicy.calendar(timeZone: TimeZone(identifier:"Asia/Karachi") ?? .current)
    init() {
        do {
            let url = try StagePaths.root().appendingPathComponent("LifeXJournal.json")
            guard url.resolvingSymlinksInPath().path == url.path else { throw InputError("Journal must not be a symbolic link.") }
            let disk = JournalFile(url:url,calendar:calendar); journal = try disk.load(); file = disk
        } catch { self.error = error.localizedDescription }
    }
    var ready:Bool { file != nil }
    func key(_ date:Date) -> String { LifeJournal.key(date,calendar:calendar) }
    func blocks(_ date:Date) -> [ScheduleBlock] { journal.overrides[key(date)] ?? Timetable.defaults(weekend:[1,7].contains(calendar.component(.weekday,from:date))) }
    @discardableResult func change(_ update:(inout LifeJournal)throws -> Void) -> Bool {
        guard let file = file else { error = "The rehearsal journal could not open. No records were replaced."; return false }
        do { var next=journal; try update(&next); try file.save(next); journal=next; error=nil; return true }
        catch { self.error=error.localizedDescription;return false }
    }
}

@MainActor struct LifeTimetableView: View {
    @EnvironmentObject private var logs:RehearsalLogs
    @State private var date=Date()
    @State private var sleep=""
    @State private var study=""
    @State private var localError:String?
    @State private var loadedDay=""
    private func time(_ value:Int)->String { String(format:"%02d:%02d",value/60,value%60) }
    private func load() { let day=logs.key(date);let check=logs.journal.checks[day];sleep=check?.sleepMinutes.map(String.init) ?? "";study=check?.selfStudyMinutes.map(String.init) ?? "";loadedDay=day }
    private func save() {
        let values=[sleep,study].map{$0.trimmingCharacters(in:.whitespacesAndNewlines)}
        guard values.allSatisfy({$0.isEmpty || Int($0).map{(0...1440).contains($0)} == true}) else {localError="Enter whole minutes from 0 to 1440, or leave blank for not logged.";return}
        localError=nil;logs.change { $0.checks[logs.key(date)] = DailyCheck(sleepMinutes:Int(values[0]),selfStudyMinutes:Int(values[1])) }
    }
    var body: some View {
        Panel("V4 timetable · Asia/Karachi") {
            HStack { DatePicker("Date",selection:$date,displayedComponents:.date); Spacer(); Button("Today") { date=Date();load() } }
            Text("Planned schedule only. Historical completion is never inferred. Optional weekday TryHackMe inside confirmed university free periods is not included in the base target.").foregroundColor(Ink.dim).font(.caption)
            let blocks=logs.blocks(date)
            let totals=(try? Timetable.totals(blocks)) ?? [:]
            Text("TryHackMe \(totals[.thm,default:0]) min · Self-study \(totals[.selfStudy,default:0]) min · Sleep \(totals[.sleep,default:0]) min").font(.headline).foregroundColor(Ink.mint)
            TimelineView(.periodic(from:.now,by:60)) { context in
                let c=logs.calendar.dateComponents([.hour,.minute],from:context.date)
                let now=(c.hour ?? 0)*60+(c.minute ?? 0)
                ForEach(Array(blocks.enumerated()),id:\.offset) { _,block in
                    let active=logs.key(date)==logs.key(context.date) && block.start<=now && now<block.end
                    HStack { Rectangle().fill(active ? Ink.mint : Ink.line).frame(width:3,height:29); Text("\(time(block.start)) – \(time(block.end))").monospacedDigit().frame(width:125,alignment:.leading); Text(block.label); Spacer(); Text("\(block.minutes)m").foregroundColor(Ink.dim); if active {Text("NOW").font(.caption.bold()).foregroundColor(Ink.mint)} }.padding(.vertical,2)
                }
            }
        }
        Panel("Actual daily check-in") {
            Text("Sleep is credited on the waking date. Enter actual reported minutes, not scheduled time.").font(.caption).foregroundColor(Ink.dim)
            HStack { TextField("Sleep minutes",text:$sleep); TextField("Self-study minutes",text:$study); Button("Save check-in") { save() }.disabled(!logs.ready || date > Date() || loadedDay != logs.key(date)) }
            if let error=localError ?? logs.error {Text(error).foregroundColor(Ink.red)}
        }.onAppear {load()}.onChange(of:date){_ in load()}
    }
}

@MainActor struct LifeStudyView:View {
    @EnvironmentObject private var logs:RehearsalLogs
    @State private var date=Date()
    @State private var entryID:UUID?
    @State private var room=""
    @State private var minutes=""
    @State private var roomCount="0"
    @State private var notes=""
    @State private var plan="MAX"
    @State private var start=""
    @State private var end=""
    @State private var editingTerm:Int?
    @State private var localError:String?
    private var day:String {logs.key(date)}
    private func clearEntry(){entryID=nil;room="";minutes="";roomCount="0";notes=""}
    private func saveEntry(){
        guard date<=Date(), let m=Int(minutes),let r=Int(roomCount),(1...1440).contains(m),(0...10000).contains(r) else {localError="Enter valid focus minutes and room count. Future study cannot be logged.";return}
        localError=nil;let item=StudyEntry(id:entryID ?? UUID(),day:day,minutes:m,room:room,roomCount:r,notes:notes)
        if logs.change({$0.put(item)}){clearEntry()}
    }
    private func saveTerm(){
        let term=SubscriptionTerm(plan:plan,start:start,end:end)
        if logs.change({j in if let i=editingTerm,j.subscriptions.indices.contains(i){j.subscriptions[i]=term}else{j.subscriptions.append(term)}}){ editingTerm=nil;start="";end="";localError=nil }
    }
    var body:some View {
        Panel("Subscription · manually confirmed dates") {
            let today=Date(); let cal=logs.calendar
            if let term=logs.journal.subscriptions.sorted(by:{$0.start<$1.start}).last,let s=LifeJournal.date(term.start,calendar:cal),let e=LifeJournal.date(term.end,calendar:cal),let p=try? CalendarPolicy.subscription(start:s,end:e,now:today,calendar:cal){
                Text("\(term.plan) · \(String(describing:p.state).capitalized)").font(.title2.bold())
                Text("Day \(p.day.map(String.init) ?? "—") · \(p.elapsed) elapsed · \(p.remaining) remaining · expiry \(term.end) (exclusive)").monospacedDigit()
            }else{Text("No confirmed subscription term").foregroundColor(Ink.dim)}
            HStack{TextField("Plan",text:$plan);TextField("Start YYYY-MM-DD",text:$start);TextField("End YYYY-MM-DD",text:$end);Button(editingTerm == nil ? "Add term":"Save term"){saveTerm()}.disabled(!logs.ready)}
            ForEach(Array(logs.journal.subscriptions.enumerated()),id:\.offset){i,term in
                HStack{Text("\(term.plan) · \(term.start) → \(term.end)");Spacer();Button("Edit"){editingTerm=i;plan=term.plan;start=term.start;end=term.end}}
            }
            Text("No provider login or automated room completion. Enter dates from your receipt. Renewal adds a new term.").font(.caption).foregroundColor(Ink.dim)
        }
        Panel("Confirmed study history") {
            DatePicker("Study date",selection:$date,in:...Date(),displayedComponents:.date).onChange(of:date){_ in clearEntry()}
            let dated=logs.journal.studies.compactMap{LifeJournal.date($0.day,calendar:logs.calendar)}
            let count=CalendarPolicy.studyDays(dated,through:Date(),calendar:logs.calendar)
            let longest=CalendarPolicy.longestStreak(dated,through:Date(),calendar:logs.calendar)
            let total=logs.journal.minutes(day);let target=(try? Timetable.totals(logs.blocks(date)))?[.thm] ?? 0
            Text("\(total) / \(target) min today selected · \(count) study days · longest streak \(longest) days").foregroundColor(Ink.mint)
            HStack{TextField("Room / path",text:$room);TextField("Focus min",text:$minutes);TextField("Rooms completed",text:$roomCount)}
            TextField("Notes",text:$notes)
            HStack{Button(entryID == nil ? "Add study":"Save edit"){saveEntry()}.disabled(!logs.ready);if entryID != nil {Button("Cancel edit"){clearEntry()}}}
            ForEach(logs.journal.studies.filter{$0.day==day}){entry in
                HStack{VStack(alignment:.leading){Text(entry.room.isEmpty ? "Study session":entry.room);Text("\(entry.minutes) min · \(entry.roomCount) rooms · \(entry.notes)").font(.caption).foregroundColor(Ink.dim)};Spacer();Button("Edit"){entryID=entry.id;room=entry.room;minutes=String(entry.minutes);roomCount=String(entry.roomCount);notes=entry.notes};Button("Delete",role:.destructive){if confirm("Delete study entry?","Only this rehearsal record will be removed.",action:"Delete"){logs.change{$0.studies.removeAll{$0.id==entry.id}};clearEntry()}}}
                Divider()
            }
            if let error=localError ?? logs.error{Text(error).foregroundColor(Ink.red)}
        }
    }
}

@MainActor struct LifeScorePreview:View {
    @EnvironmentObject private var logs:RehearsalLogs
    @EnvironmentObject private var vm:WorkspaceModel
    @EnvironmentObject private var suite:Store
    var body:some View {
        Panel("Adherence · provisional calculation") {
            let date=Date(), day=logs.key(date)
            let totals=(try? Timetable.totals(logs.blocks(date))) ?? [:]
            let check=logs.journal.checks[day]
            let study=logs.journal.studies.filter{$0.day==day}
            let held=vm.data.courses.flatMap(\.sessions).filter{$0.date==day}
            let attended=held.filter{$0.status == .present}.count
            let workout=suite.data.workouts.first{$0.day==day}
            let recovery=suite.data.restDays.contains(day)
            let weekend=[1,7].contains(logs.calendar.component(.weekday,from:date))
            let rows:[Contribution]=[
                .init(.thm,study.isEmpty ? .pending : (try? Scoring.fraction(actual:logs.journal.minutes(day),target:totals[.thm,default:195])) ?? .pending),
                .init(.sleep,check?.sleepMinutes.flatMap{try? Scoring.fraction(actual:$0,target:480)} ?? .pending),
                .init(.selfStudy,check?.selfStudyMinutes.flatMap{try? Scoring.fraction(actual:$0,target:totals[.selfStudy,default:60])} ?? .pending),
                .init(.attendance,held.isEmpty ? .notApplicable : .logged(Decimal(attended)/Decimal(held.count))),
                .init(.gym,!suite.ready ? .notApplicable : weekend ? (recovery ? .logged(1):.pending) : (workout.map{.logged($0.complete ? 1:0)} ?? .pending))]
            if let score=try? Scoring.calculate(rows,finalized:false), logs.ready {
                HStack(alignment:.firstTextBaseline){Text(score.rank?.rawValue ?? "—").font(.system(size:45,weight:.bold)).foregroundColor(Ink.mint);Text(score.percent.map{NSDecimalNumber(decimal:$0).stringValue+"%"} ?? "Not logged");Spacer();Text("Coverage: \(score.logged)/\(score.applicable) eligible weight")}
                Text("Preview uses confirmed study, sleep, self-study, attendance and workout records. Independent discipline, diet, prayer and creatine policy links are not yet integrated. This is not a finalized overall score.").font(.caption).foregroundColor(Ink.dim)
            }else{Text("No score available until the rehearsal journal opens.")}
        }
    }
}
