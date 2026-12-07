import Foundation
import SwiftUI
import SQLite3
import AppKit
import UniformTypeIdentifiers
import UserNotifications

final class Store: ObservableObject {
    @Published private(set) var data = AppData()
    @Published var error: String?
    private var database: Database?
    private var observer: NSObjectProtocol?
    private var activeObserver: NSObjectProtocol?
    static let changed = Notification.Name("local.classpilot.pro.lifex.rehearsal.suite.changed")
    init() {
        do { let db = try Database(); database = db; data = try db.read() }
        catch { self.error = "Data could not be opened. Existing data was NOT reset. \(error.localizedDescription)" }
        observer = DistributedNotificationCenter.default().addObserver(forName:Self.changed,object:nil,queue:.main) { [weak self] _ in self?.reload() }
        activeObserver = NotificationCenter.default.addObserver(forName:NSApplication.didBecomeActiveNotification,object:nil,queue:.main) { [weak self] _ in self?.reload() }
    }
    deinit {
        if let observer = observer { DistributedNotificationCenter.default().removeObserver(observer) }
        if let activeObserver = activeObserver { NotificationCenter.default.removeObserver(activeObserver) }
    }
    var ready: Bool { database != nil }
    func reload() { do { if let db = database { data = try db.read() } } catch { self.error = error.localizedDescription } }
    @discardableResult func change(_ body: (inout AppData) throws -> Void) -> Bool {
        guard let db = database else { error = "Storage unavailable. Restart after resolving the data error."; return false }
        do {
            data = try db.update(body)
            DistributedNotificationCenter.default().postNotificationName(Self.changed,object:nil,userInfo:nil,deliverImmediately:true)
            return true
        } catch { self.error = error.localizedDescription; return false }
    }
    func toggle(_ task: RoutineTask, date: Date) {
        let day = SuiteDay.key(date)
        change { data in
            if data.checks[day,default:[]].contains(task.id) { data.checks[day]?.removeAll { $0 == task.id } }
            else { data.checks[day,default:[]].append(task.id) }
        }
    }
    func exportBackup() {
        let panel = NSSavePanel(); panel.nameFieldStringValue = "BabarSuite-\(SuiteDay.key(Date())).json"
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { reload(); let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted,.sortedKeys]; try encoder.encode(data).write(to:url,options:.atomic) }
        catch { self.error = error.localizedDescription }
    }
    func importBackup() {
        let panel = NSOpenPanel(); panel.allowedContentTypes = [.json]; panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let bytes = try Data(contentsOf:url)
            guard bytes.count <= 50_000_000 else { throw DataError.invalid }
            let restored = try JSONDecoder().decode(AppData.self,from:bytes); try restored.validate()
            let alert = NSAlert(); alert.messageText = "Replace data in BOTH apps?"
            alert.informativeText = "This restores the selected backup. A safety copy of current data will be saved beside the database before replacement."
            alert.addButton(withTitle:"Restore"); alert.addButton(withTitle:"Cancel")
            guard alert.runModal() == .alertFirstButtonReturn, let db = database else { return }
            change { latest in
                let backup = db.url.deletingLastPathComponent().appendingPathComponent("before-restore-\(UUID().uuidString).json")
                try JSONEncoder().encode(latest).write(to:backup,options:.atomic)
                latest = restored
            }
        } catch { self.error = error.localizedDescription }
    }
}
final class Reminders: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published var status = "Reminders are off. Enable to request notification permission."
    override init() { super.init(); UNUserNotificationCenter.current().delegate = self }
    func enable(tasks: [RoutineTask]) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options:[.alert,.sound]) { allowed,error in
            DispatchQueue.main.async {
                guard allowed else { self.status = error?.localizedDescription ?? "Permission denied. Enable notifications in System Settings."; return }
                self.schedule(tasks:tasks)
            }
        }
    }
    func schedule(tasks: [RoutineTask]) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            center.removePendingNotificationRequests(withIdentifiers:requests.filter { $0.identifier.hasPrefix("routine-") }.map(\.identifier))
            var candidates: [(Date,RoutineTask)] = []
            for offset in 0...2 {
                let day = Calendar.current.date(byAdding:.day,value:offset,to:Date())!
                for task in tasks where task.weekend == SuiteDay.weekend(day) {
                    let fire = Calendar.current.startOfDay(for:day).addingTimeInterval(Double(task.start*60))
                    if fire > Date() { candidates.append((fire,task)) }
                }
            }
            let batch = candidates.sorted { $0.0 < $1.0 }.prefix(48)
            let group = DispatchGroup(); let lock = NSLock(); var failed = false
            for (date,task) in batch {
                let content = UNMutableNotificationContent(); content.title = task.title
                content.body = task.detail; content.sound = .default
                let trigger = UNCalendarNotificationTrigger(dateMatching:Calendar.current.dateComponents([.year,.month,.day,.hour,.minute],from:date),repeats:false)
                group.enter()
                center.add(UNNotificationRequest(identifier:"routine-\(SuiteDay.key(date))-\(task.id)",content:content,trigger:trigger)) { error in
                    if error != nil { lock.lock(); failed = true; lock.unlock() }; group.leave()
                }
            }
            group.notify(queue:.main) {
                self.status = failed ? "Some reminders could not be scheduled. Retry in Settings." : "Next \(batch.count) reminders scheduled. Open daily and refresh after editing times. Delivery can be delayed by sleep / Do Not Disturb."
                UserDefaults.standard.set(true,forKey:"routineReminders")
            }
        }
    }
    func disable() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in center.removePendingNotificationRequests(withIdentifiers:requests.filter { $0.identifier.hasPrefix("routine-") }.map(\.identifier)) }
        UserDefaults.standard.set(false,forKey:"routineReminders"); status = "Routine reminders off."
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) { completionHandler([.banner,.sound]) }
}
final class FocusClock: ObservableObject {
    @Published var end: Date?
    @Published var remaining = 0
    private var timer: Timer?
    private var store: Store
    private var duration = 25
    private var sessionID = ""
    init(store: Store) {
        self.store = store
        let defaults = UserDefaults.standard
        if let stored = defaults.object(forKey:"focusEnd") as? Date {
            end = stored; duration = defaults.integer(forKey:"focusDuration"); sessionID = defaults.string(forKey:"focusID") ?? UUID().uuidString
            tick(); if end != nil { startTicker() }
        }
    }
    deinit { timer?.invalidate() }
    func start(_ minutes: Int) {
        guard end == nil else { return }
        duration = minutes; sessionID = UUID().uuidString; end = Date().addingTimeInterval(Double(minutes*60))
        UserDefaults.standard.set(end,forKey:"focusEnd"); UserDefaults.standard.set(minutes,forKey:"focusDuration"); UserDefaults.standard.set(sessionID,forKey:"focusID")
        let content = UNMutableNotificationContent(); content.title = "Focus block complete"; content.body = "Take a short break and record what you learned."; content.sound = .default
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier:"focus-finish",content:content,trigger:UNTimeIntervalNotificationTrigger(timeInterval:Double(minutes*60),repeats:false)), withCompletionHandler: nil)
        tick(); startTicker()
    }
    private func startTicker() { timer?.invalidate(); timer = Timer.scheduledTimer(withTimeInterval:1,repeats:true) { [weak self] _ in self?.tick() }; timer?.tolerance = 0.3 }
    private func tick() {
        guard let end = end else { return }
        remaining = max(0,Int(ceil(end.timeIntervalSinceNow)))
        if remaining == 0 { timer?.invalidate(); timer = nil }
    }
    func confirmCompleted() {
        guard let end = end, remaining == 0 else { return }
        let id = sessionID, day = SuiteDay.key(end), minutes = duration
        let saved = store.change { data in if !data.focus.contains(where: { $0.id == id }) { data.focus.append(FocusLog(id:id,day:day,minutes:minutes)) } }
        if saved { cancel() }
    }
    func cancel() { timer?.invalidate(); timer = nil; end = nil; remaining = 0; UserDefaults.standard.removeObject(forKey:"focusEnd"); UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers:["focus-finish"]) }
    var label: String { String(format:"%02d:%02d",remaining/60,remaining%60) }
}
