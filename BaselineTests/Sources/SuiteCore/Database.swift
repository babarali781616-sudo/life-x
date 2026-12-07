import Foundation
import SQLite3

final class Database {
    private var db: OpaquePointer?
    let url: URL
    init(url: URL? = nil) throws {
        let directory = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("BabarSuite",isDirectory:true)
        self.url = url ?? directory.appendingPathComponent("BabarSuite.sqlite")
        try FileManager.default.createDirectory(at:self.url.deletingLastPathComponent(),withIntermediateDirectories:true)
        guard sqlite3_open_v2(self.url.path,&db,SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX,nil) == SQLITE_OK else { throw failure() }
        sqlite3_busy_timeout(db,1500)
        try sql("PRAGMA journal_mode=WAL")
        try sql("CREATE TABLE IF NOT EXISTS state (id INTEGER PRIMARY KEY CHECK(id=1), json TEXT NOT NULL)")
        try sql("BEGIN IMMEDIATE")
        do {
            if try readOptional() == nil { try write(AppData()) }
            try sql("COMMIT")
        } catch { try? sql("ROLLBACK"); throw error }
    }
    deinit { sqlite3_close(db) }
    private func failure() -> NSError { NSError(domain:"BabarSuite.Database",code:1,userInfo:[NSLocalizedDescriptionKey:db.map { String(cString:sqlite3_errmsg($0)) } ?? "Cannot open data file."]) }
    private func sql(_ text: String) throws { guard sqlite3_exec(db,text,nil,nil,nil) == SQLITE_OK else { throw failure() } }
    private func readOptional() throws -> AppData? {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db,"SELECT json FROM state WHERE id=1",-1,&statement,nil) == SQLITE_OK else { throw failure() }
        defer { sqlite3_finalize(statement) }
        let code = sqlite3_step(statement)
        if code == SQLITE_DONE { return nil }
        guard code == SQLITE_ROW, let text = sqlite3_column_text(statement,0) else { throw failure() }
        let data = Data(String(cString:text).utf8)
        let decoded = try JSONDecoder().decode(AppData.self,from:data)
        try decoded.validate()
        return decoded
    }
    func read() throws -> AppData { guard let value = try readOptional() else { throw DataError.invalid }; return value }
    private func write(_ data: AppData) throws {
        try data.validate()
        let text = String(decoding:try JSONEncoder().encode(data),as:UTF8.self)
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db,"INSERT OR REPLACE INTO state(id,json) VALUES(1,?)",-1,&statement,nil) == SQLITE_OK else { throw failure() }
        defer { sqlite3_finalize(statement) }
        let transient = unsafeBitCast(-1,to:sqlite3_destructor_type.self)
        guard sqlite3_bind_text(statement,1,text,-1,transient) == SQLITE_OK, sqlite3_step(statement) == SQLITE_DONE else { throw failure() }
    }
    func update(_ change: (inout AppData) throws -> Void) throws -> AppData {
        try sql("BEGIN IMMEDIATE")
        do { var latest = try read(); try change(&latest); try write(latest); try sql("COMMIT"); return latest }
        catch { try? sql("ROLLBACK"); throw error }
    }
}
