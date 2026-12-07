import SwiftUI

@MainActor
struct AnalyticsView: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var tab = "Attendance"
    @State private var range = RangeSelection()
    @State private var days = 30
    var body: some View {
        Segment(values: ["Attendance","Food","Creatine"], selection: $tab) { $0 }
        if tab == "Attendance" {
            Panel("Attendance by course · %") {
                let courses = vm.data.courses.filter { !$0.archived }
                if courses.isEmpty { Text("Your course percentages will appear after you add a course.").foregroundColor(Ink.dim) }
                ForEach(courses) { c in
                    let r = AttendanceReport(c)
                    HStack { Text(c.name); Spacer(); Text("\(r.percentText) · target \(Units.text(c.targetBP, places: 2))%").foregroundColor(Ink.course(r)) }
                    Track(fraction: (r.percent ?? 0)/100, color: Ink.course(r))
                }
            }
        } else {
            RangeControls(range: $range, today: vm.today)
            if let bounds = range.bounds(today: vm.today) {
                if tab == "Food" {
                    FoodBreakdown(records: vm.data.meals.filter { bounds.contains($0.date) }, fixed: vm.data.settings.fixedPaisa)
                    FoodMonths(records: vm.data.meals, end: bounds.upperBound, fixed: vm.data.settings.fixedPaisa)
                } else {
                    Segment(values: PersonID.allCases, selection: $vm.person) { vm.data.profile($0).displayName }
                    let report = PersonReport(vm.data, vm.person)
                    PersonMetrics(report: report, bounds: bounds, today: vm.today)
                    PersonChart(name: vm.data.profile(vm.person).displayName, report: report, end: bounds.upperBound, days: $days)
                    let start = Day.monthStart(bounds.upperBound)
                    let result = report.summary(start...bounds.upperBound)
                    Panel("\(Day.title(start, "MMMM yyyy")) · \(vm.data.profile(vm.person).displayName)") {
                        Text("\(Units.grams(result.mg)) through \(Day.title(bounds.upperBound)) · \(result.taken) taken days · \(result.skips) skipped days.")
                    }
                }
            }
        }
    }
}
