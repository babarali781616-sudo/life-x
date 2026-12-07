import SwiftUI
import Combine

@main
@MainActor
struct ClassPilotApp: App {
    @StateObject private var vm = WorkspaceModel()
    @StateObject private var suite: Store
    @StateObject private var focus: FocusClock
    @StateObject private var reminders = Reminders()
    @StateObject private var styleProfiles = StyleProfileSession()
    @StateObject private var lifeLogs = RehearsalLogs()
    init() { let s = Store(); _suite = StateObject(wrappedValue:s); _focus = StateObject(wrappedValue:FocusClock(store:s)) }
    var body: some Scene {
        WindowGroup("LIFE X — Rehearsal") { WorkspaceView().environmentObject(vm).environmentObject(suite).environmentObject(focus).environmentObject(reminders).environmentObject(lifeLogs).environmentObject(styleProfiles) }
            .commands {
                CommandGroup(replacing: .newItem) {
                    Button("New Record") { vm.newItem() }.keyboardShortcut("n")
                        .disabled(vm.editor != nil || vm.page == .analytics || vm.page == .settings || vm.page == .style)
                }
                CommandGroup(replacing: .appSettings) {
                    Button("Settings…") { vm.go(.settings) }.keyboardShortcut(",").disabled(vm.editor != nil)
                }
            }
    }
}
@MainActor
struct WorkspaceView: View {
    @EnvironmentObject var vm: WorkspaceModel
    @EnvironmentObject var suite: Store
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @AppStorage("lifex.glass.motion") private var motion = GlassDefaults.motion
    @AppStorage(StyleAppearance.key) private var styleAppearance = StyleAppearance.system
    let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 10) {
                    Image(systemName: "square.stack.3d.up").font(.title2).foregroundColor(Ink.mint)
                    Text("LIFE X").font(.system(size: 20, weight: .semibold))
                }.padding(.horizontal, 16).padding(.vertical, 28)
                ScrollView {
                    VStack(alignment: .leading, spacing: 3) {
                        ForEach(Page.allCases) { p in
                            Button { vm.go(p) } label: {
                                HStack(spacing: 12) {
                                    Capsule().fill(p == vm.page ? Ink.mint : .clear).frame(width: 3, height: 19)
                                    Image(systemName: p.icon).frame(width: 21)
                                    Text(p.rawValue)
                                    Spacer()
                                }.padding(.horizontal, 9).frame(height: 40)
                                    .foregroundColor(p == vm.page ? Ink.mint : Ink.dim)
                                    .contentShape(Rectangle())
                            }.buttonStyle(GlassNavigationStyle(selected: p == vm.page)).accessibilityAddTraits(p == vm.page ? .isSelected : [])
                                .padding(.horizontal, 9)
                        }
                    }
                }
                Spacer()
                Label("ISOLATED REHEARSAL", systemImage: "internaldrive").font(.caption).foregroundColor(Ink.dim).padding(16)
            }.padding(.vertical, 8).frame(width: 218).lifeGlass(base: Ink.side, tint: Ink.mint, largeSurface: true).padding(8)
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(vm.page.rawValue).font(.system(size: 26, weight: .semibold))
                    Spacer()
                    Text(Day.title(vm.today, "MMMM yyyy")).font(.subheadline).foregroundColor(Ink.dim)
                }.padding(.horizontal, 26).padding(.vertical, 20).lifeGlass(largeSurface: true).padding([.top, .horizontal], 8)
                if let error = vm.startupError, vm.page != .style {
                    Panel("Database could not open") {
                        Text(error); Button("Retry opening database") { vm.reopen() }
                    }.padding(24)
                    Spacer()
                } else if vm.page == .discipline || vm.page == .lift {
                    if suite.ready { if vm.page == .discipline { DisciplineRoot() } else { LiftRoot() } }
                    else { Text(suite.error ?? "Suite database unavailable").padding(24) }
                } else {
                    ScrollViewReader { reader in
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) { page(reader) }
                                .padding(24).frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }.id(vm.page).transition(.opacity)
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }.frame(minWidth: vm.page == .style ? 760 : 1000, idealWidth: 1190, minHeight: 625, idealHeight: 755)
            .background(GlassBackdrop()).foregroundColor(Ink.text).preferredColorScheme(vm.page == .style ? styleAppearance.scheme : .dark)
            .buttonStyle(SquareStyle())
            .overlay(alignment: .bottomTrailing) {
                if let note = vm.notice {
                    Text(note).padding(12).lifeGlass(base: Ink.raised, tint: Ink.mint)
                        .padding(16).allowsHitTesting(false)
                }
            }
            .animation(reduceMotion || motion <= 0 ? nil : .easeInOut(duration: 0.19), value: vm.page)
            .onReceive(timer) { date in let key = Day.key(date); if vm.today != key { vm.today = key } }
            .sheet(item: $vm.editor) { editor in editorView(editor).environmentObject(vm) }
    }
    @ViewBuilder private func page(_ reader: ScrollViewProxy) -> some View {
        switch vm.page {
        case .overview: LifeScorePreview(); OverviewView()
        case .timetable: LifeTimetableView()
        case .thm: LifeStudyView()
        case .discipline: DisciplineRoot()
        case .lift: LiftRoot()
        case .style: StyleWorkbench()
        case .classes: AttendanceView()
        case .food: FoodView()
        case .creatine:
            CreatineView(revealDay: {
                DispatchQueue.main.async { reader.scrollTo("creatine-day-detail", anchor: .top) }
            })
        case .analytics: AnalyticsView()
        case .settings: SettingsView()
        }
    }
    @ViewBuilder func editorView(_ editor: Editor) -> some View {
        switch editor {
        case .course(let c): CourseForm(course: c)
        case .session(let id, let s): SessionForm(courseID: id, session: s)
        case .meal(let m): MealForm(meal: m, existing: vm.data.meals.contains { $0.id == m.id })
        case .intake(let d): IntakeForm(entry: d)
        case .skip(let s): SkipForm(skip: s)
        case .restore(let file): ImportView(file: file)
        case .style(let original, let restored): StyleProfileEditor(original: original, restored: restored)
        }
    }
}
