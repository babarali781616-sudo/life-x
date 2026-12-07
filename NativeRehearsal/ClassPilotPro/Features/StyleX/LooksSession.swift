import SwiftUI
import AppKit
import ImageIO
import UniformTypeIdentifiers
import UserNotifications

enum LocalLookImage {
    @MainActor static func pick() throws -> Data? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.jpeg,.png,.heic,.tiff]
        panel.canChooseDirectories = false; panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        let options = [kCGImageSourceShouldCache:false] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(url as CFURL,options) else { throw StyleProfileIssue("The image could not be opened.") }
        return try jpeg(source)
    }
    static func jpeg(_ source: CGImageSource) throws -> Data {
        let settings: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
            kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:1080,kCGImageSourceShouldCacheImmediately:true]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source,0,settings as CFDictionary) else { throw StyleProfileIssue("Unsupported or unreadable image.") }
        let output = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(output as CFMutableData,UTType.jpeg.identifier as CFString,1,nil) else { throw StyleProfileIssue("Image conversion failed.") }
        // Render into a fresh JPEG. Source EXIF, GPS and file names are excluded.
        CGImageDestinationAddImage(dest,cg,[kCGImageDestinationLossyCompressionQuality:0.72] as CFDictionary)
        guard CGImageDestinationFinalize(dest), output.length <= 700_000 else { throw StyleProfileIssue("This image is too detailed. Try a smaller photo.") }
        return output as Data
    }
}

@MainActor final class LooksSession: ObservableObject {
    @Published private(set) var state: LooksSnapshot?
    @Published var message: String?
    @Published var busy = false
    private var store: LooksStore?
    private let cache = NSCache<NSString,NSImage>()
    private var remindersGeneration = 0
    func open() {
        do {
            let disk = try LooksStore(url:StagePaths.root().appendingPathComponent(LooksStore.filename))
            store = disk; state = try disk.load()
            cache.countLimit = 8; cache.totalCostLimit = 24 * 1024 * 1024
            syncReminders()
        } catch { state = nil; store = nil; message = error.localizedDescription }
    }
    @discardableResult func change(image: (UUID,Data)? = nil, _ edit: (inout LooksData)throws -> Void) -> Bool {
        guard let disk = store, let original = state, !busy else { return false }
        do {
            let next = try disk.change(original.revision,image:image,edit)
            accept(next,replacing:original.data)
            return true
        } catch { state = try? disk.load(); message = error.localizedDescription; return false }
    }
    private func accept(_ next:LooksSnapshot,replacing old:LooksData) {
        state = next; cache.removeAllObjects()
        if next.data.wardrobeLedger?.remindersOn != old.wardrobeLedger?.remindersOn || (next.data.wardrobeLedger?.remindersOn == true && next.data.colourNotebook?.wardrobe != old.colourNotebook?.wardrobe) || next.data.reminderOn != old.reminderOn || next.data.paused != old.paused ||
            next.data.reminderMinute != old.reminderMinute || next.data.supplies != old.supplies { syncReminders() }
    }
    func changeWardrobe(_ cmd:WardrobeCommand,expected:UUID,encodedMedia:Any) async throws {
        guard let disk=store,let old=state,!busy,old.revision==expected else{throw StyleProfileIssue("The notebook changed or is busy. Reopen the wardrobe and try again.")}
        let url=disk.url
        busy=true
        defer {busy=false}
        do {
            let next=try await Task.detached(priority:.userInitiated) {
                let bytes=try JSONSerialization.data(withJSONObject:encodedMedia)
                let media=try JSONDecoder().decode([WardrobeMedia].self,from:bytes)
                let worker=try LooksStore(url:url)
                return try worker.change(expected,wardrobeMedia:media,wardrobeCopies:cmd.copies ?? []){try WardrobeRules.apply(cmd,to:&$0)}
            }.value
            accept(next,replacing:old.data)
        } catch {state=try? disk.load();throw error}
    }
    func shoppingPurchase(_ p: PurchaseInput, expected: UUID, thumbnail: Data?) throws {
        guard let disk = store, let old = state, !busy else { throw StyleProfileIssue("The notebook is busy.") }
        do {
            let next = try disk.shoppingPurchase(p, expected: expected, thumbnail: thumbnail)
            accept(next, replacing: old.data)
        } catch { state = try? disk.load(); throw error }
    }
    func wardrobePhoto(_ id:UUID,size:WardrobeImageSize)throws -> (data:Data,mime:String,kept:Bool) {
        guard let store=store else{throw StyleProfileIssue("Open the local notebook.")}
        return try store.wardrobeImage(id,size:size)
    }
    func requestWardrobeReminders() {
        UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound]) { allowed,error in
            Task { @MainActor in
                if allowed {self.change {d in var ledger=d.wardrobeLedger ?? WardrobeLedger();ledger.remindersOn=true;d.wardrobeLedger=ledger}}
                else {self.message=error?.localizedDescription ?? "Allow LIFE X notifications in System Settings to enable maintenance reminders."}
            }
        }
    }
    func shoppingPhoto(_ id:UUID)throws -> Data {
        guard let store=store,state?.data.lifestylePlanner?.photos.contains(id)==true else {throw StyleProfileIssue("Shopping photo unavailable.")}
        return try store.photo(id)
    }
    func radarPhoto(_ id:UUID)throws -> Data {
        guard let store=store,state?.data.fashionRadar?.photoIDs.contains(id)==true else {throw StyleProfileIssue("Photo is unavailable.")}
        return try store.photo(id)
    }
    func stylistStudyImage(_ id:UUID)throws -> Data {
        guard let store=store,state?.data.stylistBook?.study?.photo==id else{throw StyleProfileIssue("No analysis image.")}
        return try store.photo(id)
    }
    func colourPhoto(_ id: UUID) throws -> Data {
        guard let store = store, state?.data.colourNotebook?.photoID == id else { throw StyleProfileIssue("No draping photo is saved.") }
        return try store.photo(id)
    }
    func picture(_ id: UUID) -> NSImage? {
        let key = id.uuidString as NSString
        if let found = cache.object(forKey:key) { return found }
        guard let data = try? store?.photo(id), let source = CGImageSourceCreateWithData(data as CFData,nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source,0,[kCGImageSourceCreateThumbnailFromImageAlways:true,kCGImageSourceThumbnailMaxPixelSize:720] as CFDictionary) else { return nil }
        let result = NSImage(cgImage:image,size:NSSize(width:image.width,height:image.height))
        cache.setObject(result,forKey:key,cost:image.bytesPerRow * image.height); return result
    }
    func backup(restore: Bool) {
        guard let disk = store, let current = state, !busy else { return }
        let url: URL
        if restore {
            let p = NSOpenPanel(); p.allowsMultipleSelection = false
            guard p.runModal() == .OK, let choice = p.url else { return }; url = choice
            guard confirm("Restore LOOKS X?", "Replace LOOKS X notes, routines, inventory, colour notebook and photos with the selected backup? The STYLE X profile has its own backup.", action:"Restore") else { return }
        } else {
            let p = NSSavePanel(); p.nameFieldStringValue = "LOOKS X backup.sqlite"
            guard p.runModal() == .OK, let choice = p.url else { return }; url = choice
        }
        let location = disk.url
        let stage = location.deletingLastPathComponent().deletingLastPathComponent().resolvingSymlinksInPath().standardizedFileURL
        if !restore && url.resolvingSymlinksInPath().standardizedFileURL.path.hasPrefix(stage.path + "/") {
            message = "Choose a backup destination outside the managed rehearsal folder."; return
        }
        busy = true
        Task {
            do {
                try await Task.detached {
                    let worker = try LooksStore(url:location)
                    if restore { _ = try worker.restore(from:url,expected:current.revision) } else { try worker.export(to:url) }
                }.value
                state = try disk.load(); cache.removeAllObjects(); syncReminders()
                message = restore ? "LOOKS X backup restored." : "LOOKS X backup exported, including private photos."
            } catch { message = error.localizedDescription }
            busy = false
        }
    }
    func requestReminders() {
        UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound]) { allowed,error in
            Task { @MainActor in
                if allowed { self.change { $0.reminderOn = true } }
                else { self.message = error?.localizedDescription ?? "Notifications are off. Enable them in macOS System Settings." }
            }
        }
    }
    private func syncReminders() {
        remindersGeneration += 1
        let generation = remindersGeneration
        guard let d = state?.data else { return }
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            Task { @MainActor in
                guard self.remindersGeneration == generation else { return }
                center.removePendingNotificationRequests(withIdentifiers:pending.map(\.identifier).filter { $0.hasPrefix("looksx.") })

                func add(_ id: String,_ title: String,_ date: DateComponents,_ repeatIt: Bool) {
                    let c = UNMutableNotificationContent(); c.title = title
                    c.body = "Open your private LOOKS X workspace."
                    center.add(UNNotificationRequest(identifier:"looksx."+id,content:c,trigger:UNCalendarNotificationTrigger(dateMatching:date,repeats:repeatIt))) { error in
                        if let error = error { Task { @MainActor in self.message = error.localizedDescription } }
                    }
                }
                if d.wardrobeLedger?.remindersOn == true {
                    let due=(d.colourNotebook?.wardrobe ?? []).compactMap {g -> (UUID,String,Date)? in
                        guard let x=g.details,x.status != "Archived",WardrobeRules.day(x.reminder) else{return nil}
                        let a=x.reminder.split(separator:"-").compactMap{Int($0)}
                        guard let date=Calendar.current.date(from:DateComponents(year:a[0],month:a[1],day:a[2],hour:18)),date>Date() else{return nil}
                        return (g.id,g.name,date)
                    }.sorted{$0.2<$1.2}
                    for (id,name,date) in due.prefix(32) {add("wardrobe."+id.uuidString,"Garment care · "+name,Calendar.current.dateComponents([.year,.month,.day,.hour,.minute],from:date),false)}
                }
                guard d.reminderOn && !d.paused else {return}
                add("daily","Personal routine",DateComponents(hour:d.reminderMinute/60,minute:d.reminderMinute%60),true)
                let due = d.supplies.compactMap { item -> (UUID,Date)? in
                    guard let day = item.replaceOn, let time = Calendar.current.date(bySettingHour:d.reminderMinute/60,minute:d.reminderMinute%60,second:0,of:day), time > Date() else { return nil }
                    return (item.id,time)
                }.sorted { $0.1 < $1.1 }
                for (id,date) in due.prefix(10) { add(id.uuidString,"Maintenance reminder",Calendar.current.dateComponents([.year,.month,.day,.hour,.minute],from:date),false) }
            }
        }
    }
}

@MainActor func copyStyleText(_ string: String) {
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(string,forType:.string)
}

@MainActor struct StyleChoice: View {
    let label: String
    let choices: [String]
    @Binding var value: String
    var body: some View {
        Picker(label,selection:$value) {
            if value.isEmpty && !choices.contains("") { Text("Choose…").tag("") }
            ForEach(choices.contains(value) || value.isEmpty ? choices : [value]+choices,id:\.self) { Text($0).tag($0) }
        }.pickerStyle(.menu)
    }
}
