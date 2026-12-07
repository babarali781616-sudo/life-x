import XCTest
@testable import StyleXCore

final class StyleProfileTests: XCTestCase {
    private var root: URL!
    private var file: StyleProfileFile { StyleProfileFile(root: root) }
    private var currentURL: URL { root.appendingPathComponent(StyleProfileFile.filename) }
    private var backupURL: URL { root.appendingPathComponent(StyleProfileFile.previousFilename) }

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try FileManager.default.removeItem(at: root) }

    func testLegacyStageOpensWithCorrectSeedWithoutAnyWrite() throws {
        let current = try file.load()
        let p = current.profile
        XCTAssertNil(current.revision)
        XCTAssertEqual([p.name, p.gender, p.location, p.occupation], ["Babar Ali", "Male", "Punjab, Pakistan", "University student"])
        XCTAssertEqual([p.bodyShape, p.faceShape, p.complexion], ["Trapezoid", "Diamond", "Tanned"])
        XCTAssertTrue(p.reassessFace)
        XCTAssertEqual(StyleQuantity.basics.compactMap { p[$0] }, [20, 170.18, 60, 65])
        XCTAssertTrue(p.skinTone.isEmpty && p.undertone.isEmpty && p.occasions.isEmpty && p.budget.isEmpty)
        XCTAssertEqual(p.styles, StyleProfile.initialStyles)
        XCTAssertEqual(p.completion.filled, 12)
        XCTAssertEqual(p.completion.total, 16)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: root.path), [])
    }

    func testEveryEditedFieldAndClearedMeasurementSurviveReopening() throws {
        var draft = StyleProfileDraft(StyleProfile())
        draft.profile.name = "  Sam  "
        draft.profile.gender = "Other"
        draft.profile.occupation = "Designer"
        draft.profile.location = "Cape Town"
        draft.profile.hemisphere = .southern
        draft.profile.bodyShape = "Rectangle"
        draft.profile.faceShape = "Oval"
        draft.profile.reassessFace = false
        draft.profile.complexion = "Medium"
        draft.profile.skinTone = "Light brown"
        draft.profile.undertone = "Warm"
        draft.profile.styles = ["Casual", "Classic"]
        draft.profile.occasions = ["Work", "Weddings"]
        draft.profile.budget = StyleProfile.budgets[1]
        for (index, key) in StyleQuantity.allCases.enumerated() { draft.numbers[key] = "\(35 + index)" }
        draft.numbers[.weight] = "62,5"
        let edited = try draft.resolved()
        XCTAssertEqual(edited.name, "Sam")
        XCTAssertEqual(edited[.weight], 62.5)
        let saved = try file.save(edited, replacing: nil)
        XCTAssertEqual(try StyleProfileFile(root: root).load(), saved)
        XCTAssertEqual(edited.completion.filled, edited.completion.total)
        var next = StyleProfileDraft(try file.load().profile)
        next.numbers[.neck] = ""
        _ = try file.save(next.resolved(), replacing: saved.revision)
        let loaded = try file.load().profile
        XCTAssertNil(loaded[.neck])
        XCTAssertEqual(loaded[.torso], edited[.torso])
        XCTAssertEqual(loaded.completion.filled, 16)
    }

    func testInvalidNumericalInputCannotCommitOldValue() throws {
        let start = try file.save(StyleProfile(), replacing: nil)
        for (key, text) in [(StyleQuantity.age, "20.5"), (.age, "151"), (.height, "0"), (.weight, "-2"), (.arms, "NaN"), (.waist, "4x")] {
            var draft = StyleProfileDraft(start.profile)
            draft.numbers[key] = text
            XCTAssertThrowsError(try file.save(draft.resolved(), replacing: start.revision))
        }
        XCTAssertEqual(try file.load(), start)
    }

    func testQuarterBoundariesInBothHemispheres() {
        XCTAssertEqual((1...12).map(StyleHemisphere.northern.season), ["Winter","Winter","Spring","Spring","Spring","Summer","Summer","Summer","Autumn","Autumn","Autumn","Winter"])
        XCTAssertEqual((1...12).map(StyleHemisphere.southern.season), ["Summer","Summer","Autumn","Autumn","Autumn","Winter","Winter","Winter","Spring","Spring","Spring","Summer"])
    }

    func testStaleEditAndSecondCreateLeaveLatestRevisionIntact() throws {
        let s1 = try file.save(StyleProfile(), replacing: nil)
        var p = s1.profile
        p.name = "Latest"
        let s2 = try file.save(p, replacing: s1.revision)
        XCTAssertThrowsError(try file.save(s1.profile, replacing: s1.revision))
        XCTAssertThrowsError(try file.save(s1.profile, replacing: nil))
        XCTAssertEqual(try file.load(), s2)
    }

    func testBackupExportRestoreAndPreviousRevision() throws {
        let first = try file.save(StyleProfile(), replacing: nil)
        let exported = try StyleProfileFile.encode(first)
        var changed = first.profile
        changed.styles = ["Smart casual"]
        let second = try file.save(changed, replacing: first.revision)
        XCTAssertEqual(try StyleProfileFile.decode(Data(contentsOf: backupURL)), first)
        let restored = try file.save(StyleProfileFile.decode(exported).profile, replacing: second.revision)
        XCTAssertEqual(try file.load().profile, first.profile)
        XCTAssertNotEqual(restored.revision, first.revision)
        XCTAssertEqual(try StyleProfileFile.decode(Data(contentsOf: backupURL)), second)
        XCTAssertEqual(try file.save(restored.profile, replacing: restored.revision), restored)
        XCTAssertEqual(try StyleProfileFile.decode(Data(contentsOf: backupURL)), second)
    }

    func testMalformedAndFutureDataArePreserved() throws {
        for json in ["{", "{}", #"{"format":"LIFE X Style Profile","version":2}"#] {
            let bytes = Data(json.utf8)
            try bytes.write(to: currentURL)
            XCTAssertThrowsError(try file.load())
            XCTAssertThrowsError(try file.save(StyleProfile(), replacing: nil))
            XCTAssertEqual(try Data(contentsOf: currentURL), bytes)
        }
    }

    func testLinkedFilesAndFailedRecoveryCopyDoNotOverwriteData() throws {
        let other = root.appendingPathComponent("other")
        try Data("keep".utf8).write(to: other)
        try FileManager.default.createSymbolicLink(at: currentURL, withDestinationURL: other)
        XCTAssertThrowsError(try file.load())
        XCTAssertThrowsError(try file.save(StyleProfile(), replacing: nil))
        try FileManager.default.removeItem(at: currentURL)
        try FileManager.default.linkItem(at: other, to: currentURL)
        XCTAssertThrowsError(try file.save(StyleProfile(), replacing: nil))
        try FileManager.default.removeItem(at: currentURL)
        let first = try file.save(StyleProfile(), replacing: nil)
        try FileManager.default.createSymbolicLink(at: backupURL, withDestinationURL: other)
        var changed = first.profile
        changed.name = "Changed"
        XCTAssertThrowsError(try file.save(changed, replacing: first.revision))
        XCTAssertEqual(try file.load(), first)
        XCTAssertEqual(try Data(contentsOf: other), Data("keep".utf8))
    }

    func testOtherStoresAndSettingsStayByteIdentical() throws {
        let unrelated = ["ClassPilot.sqlite", "BabarSuite.sqlite", "LifeXJournal.json", "settings.plist"].map { root.appendingPathComponent($0) }
        for path in unrelated { try Data(path.lastPathComponent.utf8).write(to: path) }
        let first = try file.save(StyleProfile(), replacing: nil)
        var changed = first.profile
        changed.location = "Lahore"
        _ = try file.save(changed, replacing: first.revision)
        for path in unrelated { XCTAssertEqual(try Data(contentsOf: path), Data(path.lastPathComponent.utf8)) }
    }

    func testOversizedFileCannotBeLoadedOrReplaced() throws {
        let bytes = Data(repeating: 65, count: 256 * 1024 + 1)
        try bytes.write(to: currentURL)
        XCTAssertThrowsError(try StyleProfileFile.readDocument(at: currentURL))
        XCTAssertThrowsError(try file.load())
        XCTAssertThrowsError(try file.save(StyleProfile(), replacing: nil))
        XCTAssertEqual(try Data(contentsOf: currentURL), bytes)
    }

    func testInvalidImportedPreferenceAndMeasurementAreRejected() throws {
        var p = StyleProfile()
        p.styles = ["Casual", "Casual"]
        XCTAssertThrowsError(try file.save(p, replacing: nil))
        p.styles = []
        p.quantities["invalid"] = 99
        XCTAssertThrowsError(try file.save(p, replacing: nil))
        XCTAssertFalse(FileManager.default.fileExists(atPath: currentURL.path))
    }
}
