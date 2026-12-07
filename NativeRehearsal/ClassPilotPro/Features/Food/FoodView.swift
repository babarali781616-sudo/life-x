import SwiftUI

@MainActor
struct FoodView: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var range = RangeSelection()
    @State private var source = "All"
    func money(_ n: Int) -> String { Units.money(n, fixed: vm.data.settings.fixedPaisa) }
    var body: some View {
        let bounds = range.bounds(today: vm.today)
        let filtered = vm.data.meals.filter { source == "All" || $0.source.rawValue == source }
        let rows = filtered.filter { bounds?.contains($0.date) == true }.sorted { ($0.date, $0.time ?? "", $0.createdAt) > ($1.date, $1.time ?? "", $1.createdAt) }
        let stats = FoodReport(records: rows)
        Panel("Log today’s meals") {
            HStack {
                ForEach([MealType.breakfast,.lunch,.dinner], id: \.self) { t in
                    Button("+ \(t.rawValue)") { vm.editor = .meal(Meal(date: vm.today, type: t)) }
                }
                Spacer()
                Button("Add meal") { vm.editor = .meal(Meal(date: vm.today)) }.buttonStyle(SquareStyle(selected: true))
            }
        }
        RangeControls(range: $range, today: vm.today)
        Segment(values: ["All","Mess","Outside"], selection: $source) { $0 }
        HStack {
            Metric(label: "Recorded spend", value: money(stats.total), color: Ink.mint)
            Metric(label: "Eaten", value: "\(stats.eaten)")
            Metric(label: "Skipped", value: "\(stats.skipped)")
            Metric(label: "Avg / eaten", value: stats.average.map(money) ?? "--")
        }
        FoodBreakdown(records: rows, fixed: vm.data.settings.fixedPaisa)
        if let end = bounds?.upperBound {
            let monday = Day.offset(end, -((Day.weekday(end) + 5) % 7))
            Panel("Spending through \(Day.title(end))") {
                HStack {
                    period("Day", from: end, through: end, all: filtered)
                    period("Week · Mon–Sun", from: monday, through: end, all: filtered)
                    period("Month to date", from: Day.monthStart(end), through: end, all: filtered)
                }
            }
            FoodMonths(records: filtered, end: end, fixed: vm.data.settings.fixedPaisa)
        }
        Panel("Meal history") {
            if rows.isEmpty { Text("No meals recorded for these dates and source.").foregroundColor(Ink.dim) }
            LazyVStack(spacing: 8) {
                ForEach(rows) { m in
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(Day.title(m.date)) · \(m.type.rawValue)\(m.time.map { " · " + $0 } ?? "")")
                            Text(m.status == .skipped ? "Skipped" : "\(m.source.rawValue)\(m.vendor.isEmpty ? "" : " · " + m.vendor)").font(.caption).foregroundColor(Ink.dim)
                            if !m.description.isEmpty { Text(m.description).font(.caption) }
                            if !m.note.isEmpty { Text(m.note).font(.caption).foregroundColor(Ink.dim) }
                        }
                        Spacer()
                        Text(money(m.paisa)).monospacedDigit()
                        Button("Edit") { vm.editor = .meal(m) }
                        Button("Delete") { delete(m) }
                    }.contextMenu { Button("Edit meal") { vm.editor = .meal(m) }; Button("Delete meal") { delete(m) } }
                    Divider()
                }
            }
        }
    }
    func period(_ label: String, from: String, through: String, all: [Meal]) -> some View {
        Metric(label: label, value: money(FoodReport(records: all.filter { (from...through).contains($0.date) }).total))
    }
    func delete(_ m: Meal) {
        guard confirm("Delete this meal?", "\(m.type.rawValue) · \(m.date) · \(money(m.paisa))", action: "Delete") else { return }
        vm.perform("Meal deleted") { $0.meals.removeAll { $0.id == m.id } }
    }
}
@MainActor
struct FoodBreakdown: View {
    let records: [Meal]
    let fixed: Bool
    var body: some View {
        let report = FoodReport(records: records)
        Panel("Mess and Outside") {
            ForEach([MealSource.mess,.outside], id: \.self) { source in
                let spend = report.spend(source)
                HStack {
                    Text(source.rawValue)
                    Text("\(report.count(source)) eaten").font(.caption).foregroundColor(Ink.dim)
                    Spacer()
                    Text(Units.money(spend, fixed: fixed)).monospacedDigit()
                }
                Track(fraction: report.total == 0 ? 0 : Double(spend) / Double(report.total), color: source == .mess ? Ink.mint : Ink.blue)
            }
        }
    }
}
@MainActor
struct FoodMonths: View {
    let records: [Meal]
    let end: String
    let fixed: Bool
    var body: some View {
        let sums = Dictionary(grouping: records.filter { $0.date <= end }, by: { Day.monthStart($0.date) })
        let items = (-5...0).map { index -> BarItem in
            let start = Day.offset(Day.monthStart(end), index, unit: .month)
            let value = FoodReport(records: sums[start] ?? []).total
            return BarItem(name: Day.title(start, "MMM yyyy"), value: value, display: Units.money(value, fixed: fixed))
        }
        Panel("Monthly recorded spend · PKR") { Bars(items: items, color: Ink.blue) }
    }
}
