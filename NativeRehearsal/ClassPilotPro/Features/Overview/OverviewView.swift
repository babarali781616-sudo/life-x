import SwiftUI

@MainActor
struct OverviewView: View {
    @EnvironmentObject var vm: WorkspaceModel
    var body: some View {
        let active = vm.data.courses.filter { !$0.archived }
        let reports = active.map(AttendanceReport.init)
        let month = Day.monthStart(vm.today)...vm.today
        let food = FoodReport(records: vm.data.meals.filter { month.contains($0.date) })
        VStack(alignment: .leading, spacing: 6) {
            Text(Day.title(vm.today, "EEEE d MMMM")).font(.title.weight(.medium))
            let periods = active.flatMap { course in
                course.schedule.filter { $0.weekday == Day.weekday(vm.today) }.map { $0.time + " · " + course.name }
            }.sorted()
            if !periods.isEmpty { Text(periods.joined(separator: "     ")).foregroundColor(Ink.dim) }
        }
        HStack {
            Metric(label: "Active courses", value: "\(active.count)")
            Metric(label: "Classes attended", value: "\(reports.reduce(0) { $0 + $1.attended })", color: Ink.mint)
            Metric(label: "Classes missed", value: "\(reports.reduce(0) { $0 + $1.missed })")
            Metric(label: "Below target", value: "\(reports.filter(\.below).count)", color: reports.contains(where: { $0.below }) ? Ink.red : Ink.text)
        }
        Panel("Course attendance") {
            if active.isEmpty { Text("Add a course, set its target and log your first session.").foregroundColor(Ink.dim) }
            ForEach(active.sorted { AttendanceReport($0).below && !AttendanceReport($1).below }) { c in
                let r = AttendanceReport(c)
                HStack {
                    Button(c.name) { vm.page = .classes; vm.courseID = c.id }.buttonStyle(.plain)
                    Spacer()
                    Text("\(r.status) · \(r.percentText)").foregroundColor(Ink.course(r))
                }
                Track(fraction: (r.percent ?? 0)/100, color: Ink.course(r))
                if r.below || r.near { Text(r.instruction).font(.caption).foregroundColor(Ink.dim) }
            }
            Button("Add course") { vm.editor = .course(Course(targetBP: vm.data.settings.defaultTargetBP)) }
        }
        Panel("Food expenses this month") {
            HStack {
                Text(Units.money(food.total, fixed: vm.data.settings.fixedPaisa)).font(.title2.monospacedDigit())
                Text("recorded spend · \(food.eaten) eaten · \(food.skipped) skipped").font(.caption).foregroundColor(Ink.dim)
                Spacer()
                Button("Log meal") { vm.editor = .meal(Meal(date: vm.today)) }
            }
        }
        HStack(alignment: .top) { ForEach(PersonID.allCases) { who in ProfileCard(person: who, overview: true) } }
    }
}
