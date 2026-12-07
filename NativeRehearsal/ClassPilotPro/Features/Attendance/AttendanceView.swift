import SwiftUI

@MainActor
struct AttendanceView: View {
    @EnvironmentObject var vm: WorkspaceModel
    @State private var query = ""
    @State private var filter = "Active"
    var body: some View {
        if let id = vm.courseID, let course = vm.data.courses.first(where: { $0.id == id }) {
            CourseDetail(course: course)
        } else {
            HStack {
                Segment(values: ["Active", "At risk", "Archived"], selection: $filter) { $0 }
                Spacer()
                Button("Add course") { vm.editor = .course(Course(targetBP: vm.data.settings.defaultTargetBP)) }.buttonStyle(SquareStyle(selected: true))
            }
            Field(label: "Search courses", text: $query, hint: "Course name or code")
            let courses = vm.data.courses.filter { c in
                let r = AttendanceReport(c)
                return c.archived == (filter == "Archived") && (filter != "At risk" || r.below || r.near) &&
                    (query.isEmpty || (c.name + " " + c.code).localizedCaseInsensitiveContains(query))
            }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            if courses.isEmpty { Panel { Text(vm.data.courses.isEmpty ? "Add your first course to start logging classes." : "No courses match this filter.").foregroundColor(Ink.dim) } }
            LazyVStack(spacing: 10) {
                ForEach(courses) { c in
                    let r = AttendanceReport(c)
                    Panel {
                        HStack {
                            Button(c.name) { vm.courseID = c.id }.buttonStyle(.plain).font(.headline)
                            Text(c.code).foregroundColor(Ink.dim)
                            Spacer()
                            Text("\(r.percentText) · \(r.status)").foregroundColor(Ink.course(r))
                        }
                        Track(fraction: (r.percent ?? 0)/100, color: Ink.course(r))
                        HStack {
                            Text("\(r.attended) present · \(r.missed) missed · \(Units.text(c.targetBP, places: 2))% target").font(.caption).foregroundColor(Ink.dim)
                            Spacer()
                            if !c.archived { QuickSession(course: c, status: .present); QuickSession(course: c, status: .missed) }
                            Button("Details") { vm.courseID = c.id }
                        }
                    }.contextMenu { Button("Open course") { vm.courseID = c.id }; Button("Edit course") { vm.editor = .course(c) } }
                }
            }
        }
    }
}
@MainActor
struct QuickSession: View {
    @EnvironmentObject var vm: WorkspaceModel
    let course: Course
    let status: AttendanceStatus
    var body: some View {
        Button(status == .present ? "+ Present" : "+ Missed") {
            vm.perform("Logged \(status.rawValue) for \(course.name)") { data in
                try vm.editCourse(course.id, { $0.sessions.append(Session(date: vm.today, status: status)) }, in: &data)
            }
        }.help("Add a \(status.rawValue) session for today")
    }
}
@MainActor
struct CourseDetail: View {
    @EnvironmentObject var vm: WorkspaceModel
    let course: Course
    var body: some View {
        let r = AttendanceReport(course)
        HStack {
            Button("All courses") { vm.courseID = nil }
            Spacer()
            Button("Edit course") { vm.editor = .course(course) }
            Button(course.archived ? "Unarchive" : "Archive") {
                vm.perform("Course updated") { data in try vm.editCourse(course.id, { $0.archived.toggle() }, in: &data) }
            }
            Button("Delete") {
                guard confirm("Delete \(course.name)?", "This removes the course and its \(r.held) sessions.", action: "Delete course") else { return }
                vm.perform("Course deleted") { $0.courses.removeAll { $0.id == course.id } }
            }
        }
        Text(course.name).font(.title2.bold())
        HStack { Metric(label: "Attendance", value: r.percentText, color: Ink.course(r)); Metric(label: "Present", value: "\(r.attended)"); Metric(label: "Missed", value: "\(r.missed)"); Metric(label: "Held", value: "\(r.held)") }
        Panel("Attendance forecast") {
            Text("\(r.status) · Target \(Units.text(r.target, places: 2))%").foregroundColor(Ink.course(r))
            Text(r.instruction)
            Text("Consecutive safe misses now: \(r.safe)   ·   Attendance streak needed to recover: \(r.recover.map { String($0) } ?? "Impossible")").foregroundColor(Ink.dim)
            if let n = r.required, let remaining = r.remaining {
                Divider()
                Text("\(remaining) sessions remaining · \(n) more present required by semester end")
                Text(r.semesterMisses.map { "Permissible misses over the remaining semester: \($0)" } ?? "Semester target is mathematically impossible.").foregroundColor(r.semesterMisses == nil ? Ink.red : Ink.dim)
            } else if course.planned != nil { Text("Held sessions exceed the plan. Update the planned total for a semester forecast.").foregroundColor(Ink.amber) }
        }
        if !course.schedule.isEmpty {
            Panel("Weekly schedule") {
                ForEach(course.schedule.sorted { ($0.weekday, $0.time) < ($1.weekday, $1.time) }) { p in
                    Text("\(Day.utc.weekdaySymbols[p.weekday - 1]) · \(p.time)")
                }
            }
        }
        Panel("Session history") {
            HStack {
                if !course.archived {
                    QuickSession(course: course, status: .present); QuickSession(course: course, status: .missed)
                    Button("Add dated session") { vm.editor = .session(course.id, Session(date: vm.today)) }
                }
            }
            if course.sessions.isEmpty { Text("Your first logged session will appear here.").foregroundColor(Ink.dim) }
            LazyVStack(spacing: 6) {
                ForEach(course.sessions.reversed().sorted { $0.date > $1.date }) { s in
                    HStack {
                        Text(Day.title(s.date)).frame(minWidth: 100, alignment: .leading)
                        Text(s.status.rawValue.capitalized).foregroundColor(s.status == .present ? Ink.mint : Ink.amber)
                        Text(s.note).lineLimit(2).foregroundColor(Ink.dim)
                        Spacer()
                        Button("Edit") { vm.editor = .session(course.id, s) }
                        Button("Delete") {
                            guard confirm("Delete this session?", "\(course.name) · \(s.date) · \(s.status.rawValue)", action: "Delete") else { return }
                            vm.perform("Session deleted") { data in try vm.editCourse(course.id, { $0.sessions.removeAll { $0.id == s.id } }, in: &data) }
                        }
                    }
                    Divider()
                }
            }
        }
    }
}
