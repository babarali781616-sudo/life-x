import SwiftUI
import Charts

struct LiftRoot: View {
    @EnvironmentObject var store: Store
    @State private var section = "Workout"
    var body: some View {
        NavigationSplitView {
            VStack(alignment:.leading,spacing:20) {
                Label("LIFT X",systemImage:"dumbbell.fill").font(.headline).foregroundColor(.emberAccent).padding(.top,24)
                ForEach(["Workout","Nutrition","Progress","Rank","Settings"],id:\.self) { item in
                    Button { section = item } label: { Label(item,systemImage:icon(item)).frame(maxWidth:.infinity,alignment:.leading).padding(11) }.buttonStyle(GlassNavigationStyle(selected: section == item, tint: .emberAccent)).accessibilityAddTraits(section == item ? .isSelected : [])
                }
                Spacer()
                Text("Train. Recover.\nReturn stronger.").font(.callout).foregroundColor(.secondary)
                Text("VENTURA EDITION").font(.caption2).tracking(1.8).foregroundColor(.secondary)
            }.padding(16).lifeGlass(base: Ink.side, tint: .emberAccent, largeSurface: true).navigationSplitViewColumnWidth(210)
        } detail: {
            Group { switch section { case "Nutrition": NutritionView(); case "Progress": ProgressScreen(); case "Rank": RankView(); case "Settings": SuiteSettings(); default: WorkoutView() } }
        }.tint(.emberAccent)
        .alert("Could not complete action",isPresented:Binding(get:{ store.error != nil },set:{ if !$0 { store.error = nil } })) { Button("OK") { store.error = nil } } message: { Text(store.error ?? "") }
    }
    func icon(_ item: String) -> String { ["Workout":"dumbbell","Nutrition":"fork.knife","Progress":"chart.xyaxis.line","Rank":"seal","Settings":"slider.horizontal.3"][item]! }
}
struct WorkoutView: View {
    @EnvironmentObject var store: Store
    @State private var date = Date()
    @State private var edit: WorkoutLog?
    @State private var delete = false
    var day: String { SuiteDay.key(date) }
    var plan: (String,[Exercise]) { Seed.workout(date) }
    var logged: WorkoutLog? { store.data.workouts.first { $0.day == day } }
    var body: some View {
        Screen {
            HStack { PageTitle(eyebrow:"Your training log",title:plan.0 + ". Build with intent.",subtitle:"Record actual sets after returning to your hostel."); Spacer(); DatePicker("Workout date",selection:$date,in:...Date(),displayedComponents:.date).labelsHidden().frame(width:145) }
            HStack {
                SuiteMetric(title:"Session",value:logged?.complete == true ? "Complete":logged == nil ? "Not logged":"Draft",detail:day,tint:.emberAccent)
                SuiteMetric(title:"Logged volume",value:String(format:"%.0f kg",logged?.volume ?? 0),detail:"Only performed sets; compare same exercise",tint:.emberAccent)
                SuiteMetric(title:"Active energy",value:logged.map { String(format:"≈ %.0f kcal",$0.activeEnergy(weight:store.data.preferences.bodyWeight)) } ?? "—",detail:"Rough MET estimate, not a measured burn",tint:.emberAccent)
            }
            if plan.1.isEmpty {
                SuitePanel { VStack(alignment:.leading,spacing:14) { Text("Recovery is part of your program.").font(.title2.bold()); Text("No catch-up marathon. Keep meals, sleep and a comfortable walk on track.").foregroundColor(.secondary); Button(store.data.restDays.contains(day) ? "Undo recovery check":"Mark planned recovery complete") { store.change { data in if data.restDays.contains(day) { data.restDays.removeAll { $0 == day } } else { data.restDays.append(day) } } }.buttonStyle(SquareStyle(selected: true, color: .emberAccent)) } }
            } else {
                SuitePanel {
                    VStack(alignment:.leading,spacing:16) {
                        HStack { Text("Today's prescription").font(.title3.bold()); Spacer(); Button(logged == nil ? "Record workout":"Edit saved workout") { edit = logged ?? draft() }.buttonStyle(SquareStyle(selected: true, color: .emberAccent)) }
                        ForEach(plan.1) { exercise in
                            HStack(alignment:.top) { VStack(alignment:.leading,spacing:4) { Text(exercise.name).fontWeight(.semibold); Text(suggestion(exercise)).font(.caption).foregroundColor(.secondary) }; Spacer(); Text("\(exercise.sets) × \(exercise.low)–\(exercise.high)").monospacedDigit().fontWeight(.medium) }; Divider()
                        }
                        Text("Warm-up first. Compound lifts: rest 2–3 min. Isolation: 60–90 sec. Usually leave 1–3 clean reps in reserve (RIR). First 2 weeks: use 2 sets where 3 are listed. You can remove a set in the logger.").font(.caption).foregroundColor(.secondary)
                        if logged != nil { Button("Delete this workout…",role:.destructive) { delete = true } }
                    }
                }
            }
            SuitePanel { VStack(alignment:.leading,spacing:10) { Text("Your week").font(.headline); ForEach(0..<7,id:\.self) { offset in
                let mondayOffset = (Calendar.current.component(.weekday,from:date)+5)%7
                let d = Calendar.current.date(byAdding:.day,value:offset-mondayOffset,to:date)!
                HStack { Text(d.formatted(.dateTime.weekday(.wide))).frame(width:110,alignment:.leading); Text(Seed.workout(d).0); Spacer(); if store.data.workouts.contains(where:{ $0.day == SuiteDay.key(d) && $0.complete }) || store.data.restDays.contains(SuiteDay.key(d)) { Image(systemName:"checkmark.circle.fill").foregroundColor(.mintAccent) } }
            } } }
        }.sheet(item:$edit) { log in WorkoutEditor(log:log) }
        .alert("Delete this workout and its XP?",isPresented:$delete) { Button("Delete",role:.destructive) { store.change { $0.workouts.removeAll { $0.day == day } } }; Button("Cancel",role:.cancel) {} }
    }
    func draft() -> WorkoutLog { WorkoutLog(day:day,name:plan.0,exercises:plan.1.map { ExerciseLog(id:$0.id,name:$0.name,sets:(0..<$0.sets).map { _ in LoggedSet() }) }) }
    func suggestion(_ exercise: Exercise) -> String {
        let previous = store.data.workouts.filter { $0.day < day }.sorted { $0.day > $1.day }.compactMap { $0.exercises.first { $0.id == exercise.id } }.first
        guard let last = previous else { return exercise.note }
        let sets = last.sets.filter(\.done)
        guard !sets.isEmpty else { return exercise.note }
        let qualified = sets.count >= exercise.sets && sets.allSatisfy { $0.reps >= exercise.high && $0.rir >= 1 }
        let summary = sets.map { String(format:"%.1f kg × %d",$0.kg,$0.reps) }.joined(separator:" · ")
        return "Last: \(summary). " + (qualified ? "If form and recovery are good, consider the smallest weight increase." : "Repeat the load and work toward the top of the rep range.")
    }
}
struct WorkoutEditor: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State var log: WorkoutLog
    @State private var discard = false
    var body: some View {
        VStack(spacing:0) {
            HStack { VStack(alignment:.leading) { Text("Record what you actually did.").font(.title2.bold()); Text("\(log.name) · \(log.day)").foregroundColor(.secondary) }; Spacer(); Button("Cancel") { discard = true }; Button("Save workout") { save() }.buttonStyle(SquareStyle(selected: true, color: .emberAccent)) }.padding(22)
            Divider()
            InlineError().padding(.horizontal,22)
            ScrollView {
                VStack(alignment:.leading,spacing:18) {
                    HStack { Text("Duration (min)"); TextField("Minutes",value:$log.minutes,format:.number).frame(width:65); Picker("Effort estimate",selection:$log.effortMET) { Text("General lifting · 3.5 MET").tag(3.5); Text("Vigorous lifting · 6 MET").tag(6.0) } }
                    Text("Kg = barbell total, or one dumbbell (use the same convention every time). Bodyweight moves: 0 kg. Tick Performed only for sets you completed. RIR = estimated reps left.").font(.caption).foregroundColor(.secondary)
                    ForEach($log.exercises) { $exercise in
                        SuitePanel { VStack(alignment:.leading,spacing:10) {
                            HStack { TextField("Exercise",text:$exercise.name).font(.headline); Spacer(); Button("Remove exercise",role:.destructive) { log.exercises.removeAll { $0.id == exercise.id } } }
                            HStack { Text("Set").frame(width:40); Text("Weight (kg)").frame(width:100); Text("Reps").frame(width:80); Text("RIR").frame(width:70); Text("Performed"); Spacer() }.font(.caption).foregroundColor(.secondary)
                            ForEach($exercise.sets) { $set in
                                HStack {
                                    Text("\((exercise.sets.firstIndex { $0.id == set.id } ?? 0)+1)").frame(width:40)
                                    TextField("kg",value:$set.kg,format:.number).frame(width:100)
                                    TextField("reps",value:$set.reps,format:.number).frame(width:80)
                                    TextField("RIR",value:$set.rir,format:.number).frame(width:70)
                                    Toggle("Performed",isOn:$set.done).labelsHidden().frame(width:65)
                                    Spacer(); Button { exercise.sets.removeAll { $0.id == set.id } } label: { Image(systemName:"minus.circle") }.help("Remove set")
                                }
                            }
                            Button("Add set") { exercise.sets.append(LoggedSet()) }
                        } }
                    }
                    Button("Add custom exercise") { log.exercises.append(ExerciseLog(id:UUID().uuidString,name:"Custom exercise",sets:[LoggedSet()])) }
                    TextField("Session notes: technique, pain, substitutions…",text:$log.notes)
                    Toggle("Session finished (awards workout XP once)",isOn:$log.complete)
                    Text("Save with this off to keep a draft. Skipped sets can stay unticked. Stop an exercise if it causes sharp pain.").font(.caption).foregroundColor(.secondary)
                }.padding(22)
            }
        }.textFieldStyle(.roundedBorder).frame(width:760,height:650)
        .alert("Discard unsaved changes?",isPresented:$discard) { Button("Discard",role:.destructive) { dismiss() }; Button("Keep editing",role:.cancel) {} }
    }
    func save() {
        if log.complete && !log.exercises.flatMap(\.sets).contains(where:{ $0.done && $0.reps > 0 }) { store.error = "Record at least one performed set before marking the session complete."; return }
        if store.change({ data in data.workouts.removeAll { $0.day == log.day }; data.workouts.append(log) }) { dismiss() }
    }
}
struct MealDraft: Identifiable {
    var id = UUID().uuidString
    var day: String
    var meal: String
    var logs: [FoodLog]
}
struct NutritionView: View {
    @EnvironmentObject var store: Store
    @State private var date = Date()
    @State private var mealDraft: MealDraft?
    @State private var foodEditor = false
    var day: String { SuiteDay.key(date) }
    var totals: Nutrition { store.data.totals(day) }
    var target: Double { SuiteDay.weekend(date) ? store.data.preferences.restCalories:store.data.preferences.trainingCalories }
    var body: some View {
        Screen {
            HStack { PageTitle(eyebrow:"Food + recovery",title:"Fuel the work.",subtitle:"Log actual amounts. Enter your actual food amounts."); Spacer(); DatePicker("Food date",selection:$date,in:...Date(),displayedComponents:.date).labelsHidden().frame(width:145) }
            HStack { SuiteMetric(title:"Food energy",value:String(format:"%.0f kcal",totals.kcal),detail:String(format:"Target %.0f · difference %+.0f",target,totals.kcal-target),tint:.emberAccent); SuiteMetric(title:"Protein",value:String(format:"%.0f g",totals.protein),detail:String(format:"Target %.0f g",store.data.preferences.protein),tint:.emberAccent); SuiteMetric(title:"Carbs / fats",value:String(format:"%.0f / %.0f g",totals.carbs,totals.fat),detail:"Estimated from logged foods",tint:.emberAccent) }
            ProgressView(value:min(totals.kcal,target),total:target).tint(.emberAccent)
            Text("Food estimates depend on brand, cut and preparation. Choose the correct food and raw/cooked basis before saving.").font(.caption).foregroundColor(.secondary)
            ForEach(Seed.meals,id:\.self) { meal in
                SuitePanel {
                    HStack(alignment:.top) {
                        VStack(alignment:.leading,spacing:8) {
                            Text(meal).font(.headline)
                            let rows = store.data.foodLogs.filter { $0.day == day && $0.meal == meal }
                            if rows.isEmpty { Text("Not logged").foregroundColor(.secondary) }
                            else { ForEach(rows) { row in Text("\(row.food.name) · \(row.grams, specifier:"%.0f") g").font(.caption).foregroundColor(.secondary) } }
                        }
                        Spacer()
                        Button("Review / log meal") { open(meal) }.buttonStyle(SquareStyle(color: .emberAccent))
                    }
                }
            }
            HStack { Button("Food library / add custom food") { foodEditor = true }; Spacer(); Text("Saving the same meal replaces its entries; no double counting.").font(.caption).foregroundColor(.secondary) }
            Text("Meal logging also marks its matching routine meal in Discipline X. All values are estimates; this version does not calculate micronutrients. Supplements are not included in food totals.").font(.caption).foregroundColor(.secondary)
        }.sheet(item:$mealDraft) { draft in MealEditor(draft:draft) }.sheet(isPresented:$foodEditor) { FoodLibrary() }
    }
    func open(_ meal: String) {
        let logs = store.data.foodLogs.filter { $0.day == day && $0.meal == meal }
        
        mealDraft = MealDraft(day:day,meal:meal,logs:logs)
    }
}
struct MealEditor: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State var draft: MealDraft
    @State private var selected = "atta"
    @State private var clear = false
    var total: Nutrition { draft.logs.reduce(Nutrition()) { $0 + $1.food.nutrients($1.grams) } }
    var body: some View {
        VStack(alignment:.leading,spacing:16) {
            InlineError()
            Text(draft.meal).font(.title2.bold()); Text(draft.day + " · review food type and actual edible grams").foregroundColor(.secondary)
            ScrollView { VStack(alignment:.leading,spacing:16) {
                ForEach($draft.logs) { $row in
                    HStack { VStack(alignment:.leading,spacing:4) { Text(row.food.name); Text(row.food.basis).font(.caption).foregroundColor(.secondary) }; Spacer(); TextField("grams",value:$row.grams,format:.number).frame(width:80); Text("g"); Button { draft.logs.removeAll { $0.id == row.id } } label: { Image(systemName:"minus.circle") } }
                }
            } }
            HStack { Picker("Add food",selection:$selected) { ForEach(store.data.foods) { Text($0.name).tag($0.id) } }; Button("Add 100 g") { if let food = store.data.foods.first(where:{ $0.id == selected }) { draft.logs.append(FoodLog(day:draft.day,meal:draft.meal,food:food,grams:100)) } } }
            Text(String(format:"≈ %.0f kcal  ·  P %.1f g  ·  C %.1f g  ·  F %.1f g",total.kcal,total.protein,total.carbs,total.fat)).font(.headline)
            HStack { Button("Clear logged meal…",role:.destructive) { clear = true }; Spacer(); Button("Cancel") { dismiss() }; Button("Save meal") { if store.change({ data in data.foodLogs.removeAll { $0.day == draft.day && $0.meal == draft.meal }; data.foodLogs.append(contentsOf:draft.logs) }) { dismiss() } }.buttonStyle(SquareStyle(selected: true, color: .emberAccent)).disabled(draft.logs.isEmpty) }
        }.textFieldStyle(.roundedBorder).padding(26).frame(width:730,height:520)
        .alert("Remove this meal's logged foods?",isPresented:$clear) { Button("Remove",role:.destructive) { if store.change({ $0.foodLogs.removeAll { $0.day == draft.day && $0.meal == draft.meal } }) { dismiss() } }; Button("Cancel",role:.cancel) {} }
    }
}
struct FoodLibrary: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var selected: String?
    @State private var food = Food(id:UUID().uuidString,name:"",kcal:0,protein:0,carbs:0,fat:0,basis:"Custom values per 100 g")
    var body: some View {
        HStack(alignment:.top,spacing:22) {
            ScrollView { VStack(alignment:.leading,spacing:10) { Button("+ New food") { selected = nil; food = Food(id:UUID().uuidString,name:"",kcal:0,protein:0,carbs:0,fat:0,basis:"Custom values per 100 g") }; ForEach(store.data.foods) { item in Button(item.name) { selected = item.id; food = item }.buttonStyle(.plain).foregroundColor(selected == item.id ? .emberAccent:.primary) } } }.frame(width:240)
            VStack(alignment:.leading,spacing:14) {
                Text("Food values · per 100 g").font(.title2.bold())
                InlineError()
                TextField("Food name",text:$food.name); TextField("Source / raw or cooked basis",text:$food.basis)
                field("Calories",$food.kcal); field("Protein (g)",$food.protein); field("Carbs (g)",$food.carbs); field("Fat (g)",$food.fat)
                Text("Use packaging or a reliable food database. Existing logs keep their original values. Changes apply to future logging.").font(.caption).foregroundColor(.secondary)
                HStack { Button("Save food") { if store.change({ data in data.foods.removeAll { $0.id == food.id }; data.foods.append(food) }) { selected = food.id } }.buttonStyle(SquareStyle(selected: true, color: .emberAccent)).disabled(food.name.trimmingCharacters(in:.whitespaces).isEmpty); Spacer(); Button("Done") { dismiss() } }
            }
        }.textFieldStyle(.roundedBorder).padding(26).frame(width:750,height:450)
    }
    func field(_ title:String,_ value:Binding<Double>) -> some View { HStack { Text(title).frame(width:120,alignment:.leading); TextField(title,value:value,format:.number).frame(width:110) } }
}
struct ProgressScreen: View {
    @EnvironmentObject var store: Store
    @State private var date = Date()
    @State private var weight = 60.0
    var recent: [WeightLog] { store.data.weights.sorted { $0.day < $1.day }.suffix(60).map { $0 } }
    var mean: Double? {
        let cutoff = SuiteDay.key(Calendar.current.date(byAdding:.day,value:-6,to:Date())!)
        let values = store.data.weights.filter { $0.day >= cutoff && $0.day <= SuiteDay.key(Date()) }.map(\.kg)
        return values.isEmpty ? nil:values.reduce(0,+)/Double(values.count)
    }
    var body: some View {
        Screen {
            PageTitle(eyebrow:"Look at the trend",title:"Progress, without the noise.",subtitle:"Body weight is not a direct measurement of muscle. Compare consistent morning measurements.")
            HStack { SuiteMetric(title:"7-day mean",value:mean.map { String(format:"%.2f kg",$0) } ?? "—",detail:"Average of available entries",tint:.emberAccent); SuiteMetric(title:"Workouts",value:"\(store.data.workouts.filter(\.complete).count)",detail:"Completed sessions",tint:.emberAccent); SuiteMetric(title:"Recovery days",value:"\(Set(store.data.restDays).count)",detail:"Planned rest checked",tint:.emberAccent) }
            SuitePanel { VStack(alignment:.leading,spacing:16) { Text("Body-weight trend").font(.headline); if recent.isEmpty { Text("Add your first entry below. No invented progress data.").foregroundColor(.secondary).frame(height:150) } else { Chart(recent) { row in LineMark(x:.value("Date",SuiteDay.date(row.day)),y:.value("kg",row.kg)).foregroundStyle(Color.emberAccent); PointMark(x:.value("Date",SuiteDay.date(row.day)),y:.value("kg",row.kg)).foregroundStyle(Color.emberAccent) }.chartYScale(domain:.automatic(includesZero:false)).frame(height:220) }; HStack { DatePicker("Date",selection:$date,in:...Date(),displayedComponents:.date); TextField("kg",value:$weight,format:.number).frame(width:80).textFieldStyle(.roundedBorder); Text("kg"); Button("Save weight") { store.change { data in data.weights.removeAll { $0.day == SuiteDay.key(date) }; data.weights.append(WeightLog(day:SuiteDay.key(date),kg:weight)); if SuiteDay.key(date) == SuiteDay.key(Date()) { data.preferences.bodyWeight = weight } } }.buttonStyle(SquareStyle(selected: true, color: .emberAccent)) } } }
            SuitePanel { VStack(alignment:.leading,spacing:14) { Text("Recent workouts").font(.headline); if store.data.workouts.isEmpty { Text("Your workout history will appear here.").foregroundColor(.secondary) }; ForEach(store.data.workouts.sorted { $0.day > $1.day }.prefix(30)) { log in HStack { Text(log.day).monospacedDigit(); Text(log.name); Spacer(); Text(log.complete ? "Complete":"Draft").foregroundColor(log.complete ? .mintAccent:.secondary); Text(String(format:"%.0f kg volume",log.volume)).foregroundColor(.secondary) }; Divider() }; Text("Select a past date on Workout to edit its session. Weight entries are upserted by date; saving the same date corrects its value.").font(.caption).foregroundColor(.secondary) } }
        }.onAppear { weight = store.data.preferences.bodyWeight }
    }
}
