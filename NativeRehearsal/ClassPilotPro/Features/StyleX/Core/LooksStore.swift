import Foundation
import SQLite3
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

struct LooksSnapshot { let revision: UUID; let data: LooksData }

/// One local SQLite transaction covers the journal entry, its image and the new revision.
final class LooksStore {
    static let filename = "LooksX.sqlite"
    private static let appID = 1280856882
    private let db: OpaquePointer
    let url: URL
    private static let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    init(url: URL, readOnly: Bool = false) throws {
        self.url = url
        let fm = FileManager.default
        // Inspect link metadata even for a dangling link.
        for suffix in ["","-journal","-wal","-shm"] {
            let path = url.path + suffix
            do {
                let a = try fm.attributesOfItem(atPath:path)
                guard a[.type] as? FileAttributeType == .typeRegular, (a[.referenceCount] as? NSNumber)?.intValue == 1 else {
                    throw StyleProfileIssue("LOOKS X requires an independent local file.")
                }
            } catch let e as NSError where e.domain == NSCocoaErrorDomain && [NSFileNoSuchFileError,NSFileReadNoSuchFileError].contains(e.code) { continue }
        }
        let existed = fm.fileExists(atPath:url.path)
        var handle: OpaquePointer?
        let flags = readOnly ? SQLITE_OPEN_READONLY : SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE
        guard sqlite3_open_v2(url.path,&handle,flags | SQLITE_OPEN_FULLMUTEX | SQLITE_OPEN_NOFOLLOW,nil) == SQLITE_OK, let opened = handle else {
            sqlite3_close(handle); throw StyleProfileIssue("Could not open the local LOOKS X file.")
        }
        db = opened
        if !existed && !readOnly { guard chmod(url.path,0o600) == 0 else { throw StyleProfileIssue("Could not secure the local notebook.") } }
        sqlite3_busy_timeout(db,1800)
        sqlite3_limit(db, SQLITE_LIMIT_LENGTH, 12 * 1024 * 1024)
        try exec("PRAGMA trusted_schema=OFF")
        if readOnly { try checkSchema(); return }
        try exec("PRAGMA secure_delete=ON")
        try transaction {
            if !existed, try scalar("PRAGMA application_id") == 0 && scalar("SELECT count(*) FROM sqlite_master") == 0 {
                try exec("CREATE TABLE notebook(id INTEGER PRIMARY KEY CHECK(id=1), revision TEXT NOT NULL, payload BLOB NOT NULL)")
                try exec("CREATE TABLE photos(id TEXT PRIMARY KEY NOT NULL, jpeg BLOB NOT NULL)")
                try exec("PRAGMA application_id=\(Self.appID)")
                try exec("PRAGMA user_version=1")
                try put(LooksData())
            }
            try checkSchema()
        }
    }
    deinit { sqlite3_close(db) }
    private func failure() -> Error { StyleProfileIssue(String(cString:sqlite3_errmsg(db))) }
    private func exec(_ sql: String) throws {
        guard sqlite3_exec(db,sql,nil,nil,nil) == SQLITE_OK else { throw failure() }
    }
    private func statement<T>(_ sql: String, _ use: (OpaquePointer) throws -> T) throws -> T {
        var s: OpaquePointer?
        guard sqlite3_prepare_v2(db,sql,-1,&s,nil) == SQLITE_OK, let stmt = s else { throw failure() }
        defer { sqlite3_finalize(stmt) }
        return try use(stmt)
    }
    private func bind(_ s: OpaquePointer, _ index: Int32, _ text: String) throws {
        guard sqlite3_bind_text(s,index,text,-1,Self.transient) == SQLITE_OK else { throw failure() }
    }
    private func bind(_ s: OpaquePointer, _ index: Int32, _ bytes: Data) throws {
        let result = bytes.withUnsafeBytes { sqlite3_bind_blob(s,index,$0.baseAddress,Int32($0.count),Self.transient) }
        guard result == SQLITE_OK else { throw failure() }
    }
    private func scalar(_ sql: String) throws -> Int {
        try statement(sql) { guard sqlite3_step($0) == SQLITE_ROW else { throw failure() }; return Int(sqlite3_column_int64($0,0)) }
    }
    private func checkSchema() throws {
        guard try scalar("PRAGMA application_id") == Self.appID, [1,2].contains(try scalar("PRAGMA user_version")),
              try scalar("SELECT count(*) FROM sqlite_master WHERE type='table' AND name IN ('notebook','photos')") == 2,
              try scalar("SELECT count(*) FROM sqlite_master WHERE type IN ('view','trigger')") == 0 else { throw StyleProfileIssue("Unrecognized LOOKS X file or version.") }
        if try hasWardrobeMedia() {
            try statement("SELECT id,thumbnail,preview,original,mime FROM wardrobe_media LIMIT 0") { _ in () }
        }
    }
    private func hasWardrobeMedia() throws -> Bool { try scalar("PRAGMA user_version")==2 }
    private func enableWardrobeMedia() throws {
        if try hasWardrobeMedia(){return}
        try exec("CREATE TABLE wardrobe_media(id TEXT PRIMARY KEY NOT NULL, thumbnail BLOB NOT NULL, preview BLOB NOT NULL, original BLOB, mime TEXT)")
        try exec("PRAGMA user_version=2")
    }
    private func insertWardrobeMedia(_ m:WardrobeMedia) throws {
        try m.validate()
        try statement("INSERT INTO wardrobe_media(id,thumbnail,preview,original,mime) VALUES(?,?,?,?,?)"){s in
            try bind(s,1,m.id.uuidString);try bind(s,2,m.thumbnail);try bind(s,3,m.preview)
            if let d=m.original,let mime=m.mime{try bind(s,4,d);try bind(s,5,mime)}
            guard sqlite3_step(s)==SQLITE_DONE else{throw failure()}
        }
    }
    func wardrobeImage(_ id:UUID,size:WardrobeImageSize) throws -> (data:Data,mime:String,kept:Bool) {
        guard try hasWardrobeMedia() else{throw StyleProfileIssue("No garment photos in this notebook.")}
        return try statement("SELECT "+size.rawValue+",mime,original IS NOT NULL FROM wardrobe_media WHERE id=?"){s in
            try bind(s,1,id.uuidString)
            guard sqlite3_step(s)==SQLITE_ROW,let bytes=sqlite3_column_blob(s,0) else{throw StyleProfileIssue("No saved image at that size.")}
            let limit=size == .original ? 6*1024*1024 : size == .thumbnail ? 120_000 : 900_000
            let length=Int(sqlite3_column_bytes(s,0));guard (1...limit).contains(length) else{throw StyleProfileIssue("Image exceeds its size limit.")}
            let mime=size == .original ? sqlite3_column_text(s,1).map{String(cString:$0)} ?? "" : "image/jpeg"
            return (Data(bytes:bytes,count:length),mime,sqlite3_column_int(s,2) != 0)
        }
    }
    private func transaction<T>(_ operation: () throws -> T) throws -> T {
        try exec("BEGIN IMMEDIATE")
        do { let value = try operation(); try exec("COMMIT"); return value }
        catch { try? exec("ROLLBACK"); throw error }
    }
    func load() throws -> LooksSnapshot {
        try statement("SELECT revision,payload FROM notebook WHERE id=1") { s in
            guard sqlite3_step(s) == SQLITE_ROW, let text = sqlite3_column_text(s,0), let id = UUID(uuidString:String(cString:text)),
                  let raw = sqlite3_column_blob(s,1) else { throw StyleProfileIssue("LOOKS X notebook is incomplete.") }
            let data = try JSONDecoder().decode(LooksData.self,from:Data(bytes:raw,count:Int(sqlite3_column_bytes(s,1))))
            try data.validate()
            return LooksSnapshot(revision:id,data:data)
        }
    }
    @discardableResult private func put(_ data: LooksData) throws -> LooksSnapshot {
        try data.validate()
        let bytes = try JSONEncoder().encode(data)
        guard bytes.count <= 8 * 1024 * 1024 else { throw StyleProfileIssue("Export and trim the journal before adding more records.") }
        let id = UUID()
        try statement("INSERT OR REPLACE INTO notebook(id,revision,payload) VALUES(1,?,?)") { s in
            try bind(s,1,id.uuidString); try bind(s,2,bytes)
            guard sqlite3_step(s) == SQLITE_DONE else { throw failure() }
        }
        return LooksSnapshot(revision:id,data:data)
    }
    private func require(_ expected: UUID) throws -> LooksSnapshot {
        let current = try load()
        guard current.revision == expected else { throw StyleProfileIssue("LOOKS X changed in another window. Review the latest entries and try again.") }
        return current
    }
    private func imageIDs(_ data: LooksData) -> Set<UUID> { Set(data.entries.compactMap(\.photoID) + [data.colourNotebook?.photoID,data.stylistBook?.study?.photo].compactMap { $0 }).union(data.fashionRadar?.photoIDs ?? []).union(data.lifestylePlanner?.photos ?? []) }
    func shoppingPurchase(_ p: PurchaseInput, expected: UUID, thumbnail: Data?) throws -> LooksSnapshot {
        let previous = try require(expected)
        let planner = previous.data.lifestylePlanner
        if planner?.expenses.contains(where: { $0.id == p.id || (p.item != nil && $0.item == p.item) }) == true { return previous }
        var media = [WardrobeMedia]()
        if let item = planner?.items.first(where: { $0.id == p.item }),
           ["Clothing", "Footwear", "Accessories"].contains(item.category), let photoID = item.photo {
            let preview = try photo(photoID)
            guard let small = thumbnail ?? (preview.count <= 120_000 ? preview : nil) else {
                throw StyleProfileIssue("Reopen the item so its garment thumbnail can be prepared.")
            }
            media = [WardrobeMedia(id: UUID(), thumbnail: small, preview: preview)]
        }
        return try change(expected, wardrobeMedia: media) { data in
            try LifestyleBook.record(p, correction: false, data: &data)
            if let photo = media.first, let at = data.colourNotebook?.wardrobe.firstIndex(where: { $0.id == p.item }) {
                data.colourNotebook?.wardrobe[at].details?.images = [photo.id]
            }
        }
    }

    func change(_ expected: UUID, image: (UUID,Data)? = nil, wardrobeMedia:[WardrobeMedia] = [], wardrobeCopies:[WardrobePhotoCopy] = [], _ edit: (inout LooksData) throws -> Void) throws -> LooksSnapshot {
        try transaction {
            let old = try require(expected).data
            var next = old
            try edit(&next)
            WardrobeRules.reconcile(old,&next)
            LifestyleBook.reconcileWardrobe(old,&next)
            let previousMedia=WardrobeRules.mediaIDs(old),newMedia=WardrobeRules.mediaIDs(next)
            let additions=wardrobeMedia.map(\.id)+wardrobeCopies.map(\.destination)
            guard additions.count<=12, WardrobeRules.unique(additions),newMedia.subtracting(previousMedia)==Set(additions),
                  wardrobeCopies.allSatisfy({previousMedia.contains($0.source)}) else{throw StyleProfileIssue("Invalid garment image reference.")}
            if next.wardrobeLedger != nil || !newMedia.isEmpty {try enableWardrobeMedia()}
            for m in wardrobeMedia {try insertWardrobeMedia(m)}
            for copy in wardrobeCopies {
                try statement("INSERT INTO wardrobe_media(id,thumbnail,preview,original,mime) SELECT ?,thumbnail,preview,original,mime FROM wardrobe_media WHERE id=?"){s in
                    try bind(s,1,copy.destination.uuidString);try bind(s,2,copy.source.uuidString)
                    guard sqlite3_step(s)==SQLITE_DONE,sqlite3_changes(db)==1 else{throw StyleProfileIssue("Could not copy garment photo.")}
                }
            }
            for id in previousMedia.subtracting(newMedia) {
                try statement("DELETE FROM wardrobe_media WHERE id=?"){s in try bind(s,1,id.uuidString);guard sqlite3_step(s)==SQLITE_DONE else{throw failure()}}
            }
            let oldIDs = imageIDs(old), ids = imageIDs(next)
            guard ids.count <= 1200, ids.subtracting(oldIDs) == Set([image?.0].compactMap { $0 }) else {
                throw StyleProfileIssue("Invalid progress-photo link or collection limit.")
            }
            if let image = image { try insertPhoto(image.0,image.1) }
            for id in oldIDs.subtracting(ids) {
                try statement("DELETE FROM photos WHERE id=?") { s in
                    try bind(s,1,id.uuidString); guard sqlite3_step(s) == SQLITE_DONE else { throw failure() }
                }
            }
            return try put(next)
        }
    }
    private func insertPhoto(_ id: UUID, _ bytes: Data) throws {
        guard (4...700_000).contains(bytes.count), bytes.starts(with:[0xff,0xd8]), bytes.suffix(2) == Data([0xff,0xd9]) else {
            throw StyleProfileIssue("Invalid or oversized progress JPEG.")
        }
        try statement("INSERT INTO photos(id,jpeg) VALUES(?,?)") { s in
            try bind(s,1,id.uuidString); try bind(s,2,bytes)
            guard sqlite3_step(s) == SQLITE_DONE else { throw failure() }
        }
    }
    func photo(_ id: UUID) throws -> Data {
        try statement("SELECT jpeg FROM photos WHERE id=?") { s in
            try bind(s,1,id.uuidString)
            guard sqlite3_step(s) == SQLITE_ROW, let bytes = sqlite3_column_blob(s,0),
                  (4...700_000).contains(Int(sqlite3_column_bytes(s,0))) else { throw StyleProfileIssue("Could not read the selected photo.") }
            return Data(bytes:bytes,count:Int(sqlite3_column_bytes(s,0)))
        }
    }
    // Copy only validated records and JPEGs, never executable schema from an imported file.
    private func importFrom(_ source: LooksStore, expected: UUID) throws -> LooksSnapshot {
        try source.exec("BEGIN")
        defer { try? source.exec("ROLLBACK") }
        let state = try source.load().data
        let ids = imageIDs(state)
        guard ids.count <= 1200, try source.scalar("SELECT count(*) FROM photos") == ids.count else { throw StyleProfileIssue("Backup photo index is inconsistent.") }
        let media=WardrobeRules.mediaIDs(state), incoming=try source.hasWardrobeMedia()
        let count=incoming ? try source.scalar("SELECT count(*) FROM wardrobe_media") : 0
        guard media.count==count else{throw StyleProfileIssue("Backup garment photo index is inconsistent.")}
        return try transaction {
            _ = try require(expected)
            if incoming || state.wardrobeLedger != nil {try enableWardrobeMedia()}
            if try hasWardrobeMedia(){try exec("DELETE FROM wardrobe_media")}
            for id in media {
                let small=try source.wardrobeImage(id,size:.thumbnail),large=try source.wardrobeImage(id,size:.preview)
                let raw=small.kept ? try source.wardrobeImage(id,size:.original) : nil
                try insertWardrobeMedia(WardrobeMedia(id:id,thumbnail:small.data,preview:large.data,original:raw?.data,mime:raw?.mime))
            }
            try exec("DELETE FROM photos")
            for id in ids { try insertPhoto(id,source.photo(id)) }
            return try put(state)
        }
    }
    func export(to destination: URL) throws {
        guard destination.resolvingSymlinksInPath().standardizedFileURL != url.resolvingSymlinksInPath().standardizedFileURL else {
            throw StyleProfileIssue("Choose a separate backup file.")
        }
        let tmp = destination.deletingLastPathComponent().appendingPathComponent(".looks-\(UUID().uuidString).tmp")
        defer { try? FileManager.default.removeItem(at:tmp) }
        let target = try LooksStore(url:tmp)
        _ = try target.importFrom(self,expected:target.load().revision)
        guard rename(tmp.path,destination.path) == 0 else { throw StyleProfileIssue("Could not finish exporting the backup.") }
    }
    func restore(from source: URL, expected: UUID) throws -> LooksSnapshot {
        guard source.resolvingSymlinksInPath().standardizedFileURL != url.resolvingSymlinksInPath().standardizedFileURL else { throw StyleProfileIssue("Choose a separate backup file.") }
        return try importFrom(LooksStore(url:source,readOnly:true),expected:expected)
    }
}
