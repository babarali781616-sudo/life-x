import SwiftUI

@MainActor
struct CourseForm: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var course: Course
    @State private var target: String
    @State private var plan: String
    @State private var weekday = 2
    @State private var time = "09:00"
    @State private var scheduleError = ""
    init(course: Course) {
        _course = State(initialValue: course)
        _target = State(initialValue: Units.text(course.targetBP, places: 2))
        _plan = State(initialValue: course.planned.map { String($0) } ?? "")
    }
    var body: some View {
        EditorShell(vm.data.courses.contains { $0.id == course.id } ? "Edit course" : "New course", save: save) {
            Field(label: "Course name", text: $course.name, hint: "Data Structures")
            HStack { Field(label: "Course code (optional)", text: $course.code); Field(label: "Attendance target (%)", text: $target) }
            Field(label: "Planned semester sessions (optional)", text: $plan)
            Divider()
            Text("Weekly periods").font(.headline)
            ForEach(course.schedule) { p in
                HStack {
                    Text("\(Day.utc.weekdaySymbols[p.weekday-1]) · \(p.time)"); Spacer()
                    Button("Remove") { course.schedule.removeAll { $0.id == p.id } }
                }
            }
            HStack(alignment: .bottom) {
                SquareMenu(title: "Day", values: Array(1...7), selection: $weekday) { Day.utc.weekdaySymbols[$0-1] }.frame(width: 135)
                Field(label: "24-hour time", text: $time, hint: "09:00")
                Button("Add period") {
                    guard Day.validTime(time) else { scheduleError = "Enter a time in HH:mm format."; return }
                    guard !course.schedule.contains(where: { $0.weekday == weekday && $0.time == time }) else { scheduleError = "This weekly period already exists."; return }
                    course.schedule.append(Period(weekday: weekday, time: time)); scheduleError = ""
                }
            }
            if !scheduleError.isEmpty { Text(scheduleError).foregroundColor(Ink.amber) }
        }
    }
    func save() throws {
        var c = course
        c.name = c.name.clean
        c.targetBP = try Units.parse(target, places: 2, label: "Attendance target")
        if plan.clean.isEmpty { c.planned = nil }
        else {
            guard let n = Int(plan.clean), n >= c.sessions.count else { throw InputError("Planned sessions must be a whole number at least as large as sessions already held.") }
            c.planned = n
        }
        try vm.update("Course saved") { $0.courses.put(c) }
    }
}
@MainActor
struct SessionForm: View {
    @EnvironmentObject var vm: WorkspaceModel
    let courseID: String
    @State var session: Session
    init(courseID: String, session: Session) {
        self.courseID = courseID; _session = State(initialValue: session)
    }
    var body: some View {
        EditorShell("Class session", save: save) {
            Text(vm.data.courses.first { $0.id == courseID }?.name ?? "").foregroundColor(Ink.mint)
            DayField(label: "Class date", key: $session.date)
            Segment(values: AttendanceStatus.allCases, selection: $session.status) { $0.rawValue.capitalized }
            Field(label: "Note (optional)", text: $session.note)
        }
    }
    func save() throws {
        guard session.date <= vm.today else { throw InputError("Select today or an earlier class date.") }
        try vm.update("Session saved") { data in try vm.editCourse(courseID, { $0.sessions.put(session) }, in: &data) }
    }
}
