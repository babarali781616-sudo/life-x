import SwiftUI
import AppKit

enum Page: String, CaseIterable, Identifiable {
    case overview = "Overview", timetable = "Timetable", classes = "Class Attendance", food = "Food & Mess", creatine = "Creatine", thm = "TryHackMe", discipline = "Discipline X", lift = "Lift X", style = "STYLE X", analytics = "Analytics", settings = "Settings & Backups"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .overview: return "square.grid.2x2"
        case .timetable: return "calendar"
        case .thm: return "terminal"
        case .discipline: return "checklist"
        case .lift: return "dumbbell"
        case .style: return "tshirt"
        case .classes: return "book"
        case .food: return "fork.knife"
        case .creatine: return "drop"
        case .analytics: return "chart.bar"
        case .settings: return "slider.horizontal.3"
        }
    }
}
enum Editor: Identifiable {
    case course(Course), session(String, Session), meal(Meal), intake(Intake), skip(Skip), restore(ImportFile)
    case style(StyleSnapshot, restored: StyleProfile?)
    var id: String {
        switch self {
        case .course(let x): return "course/" + x.id
        case .session(_, let x): return "session/" + x.id
        case .meal(let x): return "meal/" + x.id
        case .intake(let x): return "intake/" + x.id
        case .skip(let x): return "skip/" + x.id
        case .restore(let x): return x.id.uuidString
        case .style: return "style/profile"
        }
    }
}
@MainActor
final class WorkspaceModel: ObservableObject {
    @Published private(set) var data = DataSet()
    @Published var page = Page.overview
    @Published var editor: Editor?
    @Published var person = PersonID.baber
    @Published var courseID: String?
    @Published var today = Day.key()
    @Published var notice: String?
    @Published var startupError: String?
    private var store: LocalStore?
    private var dismissal: DispatchWorkItem?

    init() { reopen() }
    func reopen() {
        do {
            let file = try StagePaths.store("ClassPilot.sqlite")
            let disk = try LocalStore(url: file)
            data = try disk.load()
            store = disk; startupError = nil
        } catch { startupError = error.localizedDescription; store = nil }
    }
    func update(_ message: String, _ body: (inout DataSet) throws -> Void) throws {
        guard let disk = store else { throw InputError("Open the database before making changes.") }
        var next = data
        try body(&next)
        try disk.write(next, previous: data)
        data = next
        toast(message)
    }
    func perform(_ message: String, _ body: (inout DataSet) throws -> Void) {
        do { try update(message, body) } catch { showError(error) }
    }
    func toast(_ message: String) {
        dismissal?.cancel()
        notice = message
        let item = DispatchWorkItem { [weak self] in self?.notice = nil }
        dismissal = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: item)
    }
    func showError(_ error: Error) {
        let alert = NSAlert()
        alert.messageText = "Couldn’t complete the change"
        alert.informativeText = error.localizedDescription
        alert.runModal()
    }
    func go(_ next: Page) {
        page = next
        if next == .classes { courseID = nil }
    }
    func newItem() {
        guard editor == nil, startupError == nil else { return }
        switch page {
        case .food: editor = .meal(Meal(date: today))
        case .creatine: editor = .intake(Intake(personID: person, date: today))
        case .classes where courseID != nil:
            if let c = data.courses.first(where: { $0.id == courseID }), !c.archived {
                editor = .session(c.id, Session(date: today))
            } else { editor = .course(Course(targetBP: data.settings.defaultTargetBP)) }
        case .overview, .classes: editor = .course(Course(targetBP: data.settings.defaultTargetBP))
        case .analytics, .settings, .timetable, .thm, .discipline, .lift, .style: break
        }
    }
    func openSkip(_ who: PersonID, _ day: String) {
        person = who
        editor = .skip(data.skips.first { $0.personID == who && $0.date == day } ?? Skip(personID: who, date: day))
    }
    func editCourse(_ id: String, _ body: (inout Course) throws -> Void, in data: inout DataSet) throws {
        guard let i = data.courses.firstIndex(where: { $0.id == id }) else { throw InputError("This course no longer exists.") }
        try body(&data.courses[i])
    }
}
@MainActor
@discardableResult
func confirm(_ title: String, _ detail: String, action: String) -> Bool {
    let alert = NSAlert()
    alert.alertStyle = .warning
    alert.messageText = title
    alert.informativeText = detail
    alert.addButton(withTitle: "Cancel")
    alert.addButton(withTitle: action)
    return alert.runModal() == .alertSecondButtonReturn
}
