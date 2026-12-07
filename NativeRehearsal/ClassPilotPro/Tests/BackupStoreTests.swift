import XCTest

final class BackupStoreTests: XCTestCase {
    func sample() -> DataSet {
        var d = DataSet()
        d.courses = [Course(name: "Algorithms", code: "CS", planned: 50, schedule: [Period(weekday: 2,time: "09:30")], sessions: [Session(note: "Lab")])]
        d.meals = [Meal(time: "13:15", type: .lunch, source: .outside, paisa: 18550, description: "Rice", vendor: "Campus", note: "Paid")]
        d.intakes = [Intake(personID: .baber, date: "2026-11-23", time: "09:00", amountMg: 3000, product: "Example"),
                     Intake(personID: .ali, date: "2026-11-23", amountMg: 4000)]
        d.skips = [Skip(personID: .ali, date: "2026-11-24", note: "Explicit")]
        d.profiles[0].goalMg = 3000
        d.settings.fixedPaisa = true
        return d
    }
    func testV4LosslessAndIdempotent() throws {
        let d = sample()
        let file = try Backups.decode(Backups.encode(d))
        XCTAssertEqual(file.version, 4)
        XCTAssertEqual(file.data, d)
        let merged = try file.applied(to: DataSet(), replace: false)
        XCTAssertEqual(try file.applied(to: merged, replace: false), d)
        XCTAssertEqual(try file.applied(to: d, replace: true), d)
        XCTAssertEqual(merged.profiles.count, 2)
    }
    let course = #"{"id":"web-course-7","name":"DSA","code":"","target":75,"planned":null,"sessions":[{"id":"web-session-1","status":"present","date":"2026-11-23"}]}"#
    func testLegacyV1PreservesOtherModulesOnMerge() throws {
        let json = #"{"app":"ClassPilot","version":1,"courses":[\#(course)]}"#
        let file = try Backups.decode(Data(json.utf8))
        let old = sample()
        let merged = try file.applied(to: old, replace: false)
        XCTAssertEqual(merged.meals, old.meals); XCTAssertEqual(merged.intakes, old.intakes)
        XCTAssertEqual(merged.skips, old.skips); XCTAssertEqual(merged.profiles, old.profiles)
        XCTAssertEqual(merged.courses.last?.sessions.first?.id, "web-session-1")
        XCTAssertTrue(try file.applied(to: old, replace: true).intakes.isEmpty)
    }
    func testLegacyV2SourceAndPriceMigration() throws {
        let json = #"{"app":"ClassPilot","version":2,"courses":[],"meals":[{"id":"old-1","date":"2026-11-23","type":"Breakfast","status":"ate","amount":100.05,"description":"Tea","createdAt":1795400000000},{"id":"old-2","date":"2026-11-23","type":"Dinner","status":"skipped","amount":0}]}"#
        let f = try Backups.decode(Data(json.utf8))
        XCTAssertEqual(f.data.meals[0].source, .mess); XCTAssertEqual(f.data.meals[0].paisa, 10005)
        XCTAssertEqual(f.data.meals[0].createdAt, 1795400000); XCTAssertEqual(f.data.meals[1].source, MealSource.none)
        let old = sample()
        let once = try f.applied(to: old, replace: false)
        XCTAssertEqual(once.intakes, old.intakes)
        XCTAssertEqual(try f.applied(to: once, replace: false), once)
    }
    func testNativeV3KeepsOutsideAndSeedsProfiles() throws {
        let json = #"{"app":"ClassPilot Pro","version":3,"courses":[\#(course)],"meals":[{"id":"old-food","date":"2026-11-23","type":"Lunch","status":"ate","source":"Outside","paisa":12530}]}"#
        let f = try Backups.decode(Data(json.utf8))
        XCTAssertEqual(f.data.meals[0].source, .outside); XCTAssertEqual(f.data.meals[0].paisa, 12530)
        XCTAssertEqual(f.data.profiles.map(\.displayName), ["Baber","Ali Hassan"])
        XCTAssertTrue(f.data.intakes.isEmpty)
        let old = sample()
        XCTAssertEqual(try f.applied(to: old, replace: false).intakes, old.intakes)
    }
    func testRejectsMalformedInputs() throws {
        let base = sample()
        var bad = base; bad.meals += bad.meals
        XCTAssertThrowsError(try bad.validate())
        bad = base; bad.intakes[0].date = "2026-02-30"; XCTAssertThrowsError(try bad.validate())
        bad = base; bad.intakes[0].amountMg = 0; XCTAssertThrowsError(try bad.validate())
        bad = base; bad.skips = [Skip(personID: .ali, date: "2026-11-23")]; XCTAssertThrowsError(try bad.validate())
        let json = String(decoding: try Backups.encode(base), as: UTF8.self).replacingOccurrences(of: PersonID.baber.rawValue, with: UUID().uuidString)
        XCTAssertThrowsError(try Backups.decode(Data(json.utf8)))
    }
    func testMergeRejectsChangedOwnerOrConflictingSkip() throws {
        let d = sample()
        var imported = DataSet()
        imported.intakes = [Intake(id: d.intakes[0].id,personID: .ali,date: "2026-11-23",amountMg: 1000)]
        var file = ImportFile(version: 4, data: imported, hasPreferences: true)
        XCTAssertThrowsError(try file.applied(to: d, replace: false))
        imported.intakes = []; imported.skips = [Skip(personID: .baber,date: "2026-11-23")]
        file = ImportFile(version: 4, data: imported, hasPreferences: true)
        XCTAssertThrowsError(try file.applied(to: d, replace: false))
    }
    func testPersistentStoreReopenSeedAndRejectedWrite() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("store.sqlite")
        let d = sample()
        try autoreleasepool {
            let disk = try LocalStore(url: url)
            XCTAssertThrowsError(try LocalStore(url: url))
            let initial = try disk.load()
            XCTAssertEqual(initial.profiles, DataSet().profiles)
            try disk.write(d, previous: initial)
            var invalid = d; invalid.intakes[0].amountMg = -1
            XCTAssertThrowsError(try disk.write(invalid, previous: d))
            XCTAssertEqual(try disk.load(), d)
        }
        let reopened = try LocalStore(url: url)
        XCTAssertEqual(try reopened.load(), d)
        XCTAssertEqual(try reopened.load().profiles.count, 2)
    }
}
