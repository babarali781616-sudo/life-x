import SwiftUI

@MainActor
struct ProfileCard: View {
    @EnvironmentObject var vm: WorkspaceModel
    let person: PersonID
    var overview = false
    @AppStorage("lifex.glass.radius") private var glassRadius = GlassDefaults.radius
    init(person: PersonID, overview: Bool = false) {
        self.person = person
        self.overview = overview
    }
    var body: some View {
        let profile = vm.data.profile(person)
        let report = PersonReport(vm.data, person)
        let state = report.state(vm.today)
        let mg = report.totals[vm.today] ?? 0
        Panel {
            Button {
                vm.person = person; vm.page = .creatine
            } label: {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(profile.displayName + (overview ? " Today" : "")).font(.headline)
                        Spacer()
                        Text(state.rawValue).font(.caption).foregroundColor(Ink.state(state))
                    }
                    Text(Units.grams(mg)).font(.system(size: 28, weight: .medium)).monospacedDigit()
                    if let goal = profile.goalMg {
                        Track(fraction: Double(mg)/Double(goal), color: Ink.blue)
                        Text("Personal goal · \(Units.grams(goal))").font(.caption).foregroundColor(Ink.dim)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityLabel("Select " + profile.displayName)
            HStack {
                Button("Log intake") { vm.person = person; vm.editor = .intake(Intake(personID: person, date: vm.today)) }
                Button("Mark skipped") { vm.openSkip(person, vm.today) }
            }
        }.overlay(RoundedRectangle(cornerRadius: CGFloat(glassRadius.isFinite ? min(32, max(4, glassRadius)) : GlassDefaults.radius), style: .continuous).strokeBorder(!overview && vm.person == person ? Ink.mint : Color.clear).allowsHitTesting(false))
    }
}
@MainActor
struct CreatineView: View {
    let revealDay: () -> Void
    @EnvironmentObject var vm: WorkspaceModel
    @State private var range = RangeSelection()
    @State private var selectedDay: String?
    @State private var filter = "All"
    @State private var historyPage = 0
    @State private var chartDays = 7
    init(revealDay: @escaping () -> Void) { self.revealDay = revealDay }
    var body: some View {
        HStack(alignment: .top) { ForEach(PersonID.allCases) { who in ProfileCard(person: who) } }
        let profile = vm.data.profile(vm.person)
        let report = PersonReport(vm.data, vm.person)
        Segment(values: PersonID.allCases, selection: $vm.person) { vm.data.profile($0).displayName }
        RangeControls(range: $range, today: vm.today)
        if let bounds = range.bounds(today: vm.today) {
            let day = selectedDay.flatMap { bounds.contains($0) ? $0 : nil } ?? bounds.upperBound
            PersonMetrics(report: report, bounds: bounds, today: vm.today)
            CalendarGrid(range: $range, bounds: bounds, selected: day, report: report, select: { selectedDay = $0; revealDay() })
            IntakeDayDetail(person: vm.person, day: day).id("creatine-day-detail")
            PersonChart(name: profile.displayName, report: report, end: bounds.upperBound, days: $chartDays)
            history(report: report, bounds: bounds, name: profile.displayName)
        }
    }
    func history(report: PersonReport, bounds: ClosedRange<String>, name: String) -> some View {
        let length = Day.count(bounds.lowerBound, bounds.upperBound)
        let pages = max(1, (length + 30) / 31)
        let current = min(historyPage, pages - 1)
        let last = Day.offset(bounds.upperBound, -31 * current)
        let days = (0..<min(31, length - 31 * current)).map { Day.offset(last, -$0) }
        let matches = days.filter { filter == "All" || report.state($0).rawValue == filter }
        return Panel("\(name) · daily history") {
            Segment(values: ["All"] + DayState.allCases.map(\.rawValue), selection: $filter) { $0 }
            HStack {
                Text("\(days.last ?? last) – \(last)").foregroundColor(Ink.dim)
                Spacer()
                Button("Older") { historyPage = current + 1 }.disabled(current + 1 >= pages)
                Button("Newer") { historyPage = max(0, current - 1) }.disabled(current == 0)
            }
            if matches.isEmpty { Text("No matching days on this page.").foregroundColor(Ink.dim) }
            LazyVStack(spacing: 4) {
                ForEach(matches, id: \.self) { day in
                    HStack {
                        Text(name).foregroundColor(Ink.dim)
                        Text(Day.title(day))
                        Spacer()
                        Text(report.state(day).rawValue).foregroundColor(Ink.state(report.state(day)))
                        Text(report.totals[day].map(Units.grams) ?? "—").frame(width: 72, alignment: .trailing)
                        Button("Inspect") { selectedDay = day; range.month = Day.monthStart(day); revealDay() }
                    }; Divider()
                }
            }
        }.onChange(of: bounds) { _ in historyPage = 0 }
    }
}
@MainActor
struct PersonMetrics: View {
    let report: PersonReport
    let bounds: ClosedRange<String>
    let today: String
    var body: some View {
        let s = report.summary(bounds)
        HStack {
            Metric(label: "Total grams", value: Units.grams(s.mg), color: Ink.mint)
            Metric(label: "Taken days", value: "\(s.taken)")
            Metric(label: "Skipped days", value: "\(s.skips)")
            Metric(label: "Not recorded", value: "\(s.blanks)")
        }
        HStack {
            Metric(label: "Avg / taken day", value: s.average.map(Units.grams) ?? "--")
            Metric(label: "Current streak", value: "\(report.streak(asOf: today)) days")
        }
        if report.state(today) == .blank {
            Text("Today is open. The current streak includes consecutive taken days through yesterday.").font(.caption).foregroundColor(Ink.dim)
        }
    }
}
@MainActor
struct CalendarGrid: View {
    @Binding var range: RangeSelection
    let bounds: ClosedRange<String>
    let selected: String
    let report: PersonReport
    let select: (String) -> Void
    var body: some View {
        let month = min(max(range.month, Day.monthStart(bounds.lowerBound)), Day.monthStart(bounds.upperBound))
        let offset = (Day.weekday(month) + 5) % 7
        let count = Day.count(month, Day.monthEnd(month))
        Panel("Calendar · \(Day.title(month, "MMMM yyyy"))") {
            if range.mode == "Date range" {
                HStack {
                    Button("Previous month") { range.month = Day.offset(month, -1, unit: .month) }.disabled(month <= Day.monthStart(bounds.lowerBound))
                    Button("Next month") { range.month = Day.offset(month, 1, unit: .month) }.disabled(month >= Day.monthStart(bounds.upperBound))
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(["Mon","Tue","Wed","Thu","Fri","Sat","Sun"], id: \.self) { Text($0).font(.caption).foregroundColor(Ink.dim) }
                ForEach(0..<(offset + count), id: \.self) { i in
                    if i < offset { Color.clear.frame(height: 34) }
                    else {
                        let key = Day.offset(month, i - offset)
                        let state = report.state(key)
                        let color = state == .blank ? Ink.line : Ink.state(state)
                        Button { select(key) } label: {
                            HStack {
                                Text("\(i-offset+1)").monospacedDigit()
                                Spacer()
                                if state == .taken { Image(systemName: "checkmark") }
                                if state == .skipped { Image(systemName: "minus") }
                            }.font(.caption).padding(7).frame(maxWidth: .infinity, minHeight: 34)
                                .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(state == .blank ? Ink.side.opacity(0.75) : color.opacity(0.16)))
                                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(key == selected ? Ink.text : color).allowsHitTesting(false))
                        }.buttonStyle(.plain).disabled(!bounds.contains(key)).opacity(bounds.contains(key) ? 1 : 0.35)
                            .accessibilityLabel("\(key), \(state.rawValue)").accessibilityAddTraits(key == selected ? .isSelected : [])
                    }
                }
            }
            Text("✓ Taken     − Skipped     Empty cell · Not recorded").font(.caption).foregroundColor(Ink.dim)
        }
    }
}
@MainActor
struct IntakeDayDetail: View {
    @EnvironmentObject var vm: WorkspaceModel
    let person: PersonID
    let day: String
    var body: some View {
        let name = vm.data.profile(person).displayName
        let doses = vm.data.intakes.filter { $0.personID == person && $0.date == day }.sorted { ($0.time ?? "", $0.createdAt) < ($1.time ?? "", $1.createdAt) }
        let skip = vm.data.skips.first { $0.personID == person && $0.date == day }
        Panel("\(name) · \(Day.title(day))") {
            if doses.isEmpty && skip == nil { Text("Not recorded").foregroundColor(Ink.dim) }
            if !doses.isEmpty { Text("Taken · \(Units.grams(doses.reduce(0) { $0 + $1.amountMg })) total").foregroundColor(Ink.mint) }
            ForEach(doses) { d in
                HStack {
                    VStack(alignment: .leading) {
                        Text("\(name) · \(Units.grams(d.amountMg))" + (d.time.map { " · " + $0 } ?? ""))
                        if !d.product.isEmpty { Text(d.product).font(.caption).foregroundColor(Ink.dim) }
                        if !d.note.isEmpty { Text(d.note).font(.caption) }
                    }
                    Spacer()
                    Button("Edit") { vm.editor = .intake(d) }
                    Button("Delete") {
                        guard confirm("Delete this dose for \(name)?", "\(day) · \(Units.grams(d.amountMg))", action: "Delete dose") else { return }
                        vm.perform("Dose deleted") { $0.intakes.removeAll { $0.personID == person && $0.id == d.id } }
                    }
                }
            }
            if let s = skip {
                HStack {
                    Text("\(name) · Skipped").foregroundColor(Ink.amber)
                    Text(s.note).font(.caption); Spacer()
                    Button("Edit") { vm.editor = .skip(s) }
                    Button("Remove marker") {
                        guard confirm("Remove skipped marker?", "\(name) · \(day) will become Not recorded.", action: "Remove") else { return }
                        vm.perform("Skipped marker removed") { $0.skips.removeAll { $0.personID == person && $0.id == s.id } }
                    }
                }
            }
            HStack {
                Button("Log intake for this day") { vm.editor = .intake(Intake(personID: person, date: day)) }
                if skip == nil { Button("Mark skipped") { vm.openSkip(person, day) } }
            }
        }
    }
}
@MainActor
struct PersonChart: View {
    let name: String
    let report: PersonReport
    let end: String
    @Binding var days: Int
    var body: some View {
        let items = (0..<days).map { i -> BarItem in
            let key = Day.offset(end, i + 1 - days)
            let mg = report.totals[key] ?? 0
            return BarItem(name: key, value: mg, display: report.state(key) == .taken ? Units.grams(mg) : report.state(key).rawValue)
        }
        Panel("\(name) · daily grams") {
            Segment(values: [7,30], selection: $days) { "\($0) days" }
            let window = report.summary(Day.offset(end, 1 - days)...end)
            Text("\(Units.grams(window.mg)) over \(days) days · \(window.taken) taken · \(window.skips) skipped").font(.caption).foregroundColor(Ink.dim)
            Bars(items: items)
        }
    }
}
