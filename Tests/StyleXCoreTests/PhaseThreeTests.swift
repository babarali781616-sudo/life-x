import XCTest
@testable import StyleXCore

final class PhaseThreeTests: XCTestCase {
    var dir: URL!
    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:dir, withIntermediateDirectories:false)
    }
    override func tearDownWithError() throws { try FileManager.default.removeItem(at:dir) }

    func testOlderPayloadsRemainReadableAndRetainExistingChoices() throws {
        var legacy = StyleProfile()
        legacy.styles = []
        let bytes = try JSONEncoder().encode(legacy)
        XCTAssertFalse(String(decoding:bytes,as:UTF8.self).contains("colourTraits"))
        let p = try JSONDecoder().decode(StyleProfile.self,from:bytes)
        XCTAssertNil(p.colourTraits)
        XCTAssertEqual(p.styles,[])
        let old = try JSONDecoder().decode(LooksData.self,from:JSONEncoder().encode(LooksData()))
        XCTAssertNil(old.colourNotebook)
        XCTAssertEqual(StyleProfile().styles.count,8)
    }
    func testSharedProfileCorrectionAndBackupRoundTrip() throws {
        let file = StyleProfileFile(root:dir)
        var base = StyleProfile()
        base.styles = ["Traditional Pakistani"]
        base.name = "Existing wearer"
        base.skinTone = "Recorded natural tone"
        base[.waist] = 80
        let saved = try file.save(base,replacing:nil)
        var t = ColourTraits()
        t.season = "Soft Summer"; t.contrast = "Low"; t.evidence = "Daylight comparison"
        let edit = ColourProfileEdit(complexion:"Summer tan",skinTone:base.skinTone,undertone:"Cool",styles:base.styles,traits:t)
        let update = try file.save(edit.applying(to:saved.profile),replacing:saved.revision)
        XCTAssertEqual(update.profile.frameFinishes,["Charcoal","Gunmetal","Silver","Black"])
        XCTAssertEqual(update.profile[.waist],80)
        XCTAssertEqual(update.profile.name,base.name); XCTAssertEqual(update.profile.skinTone,base.skinTone)
        XCTAssertEqual(try StyleProfileFile.decode(StyleProfileFile.encode(update)),update)
        XCTAssertEqual(try StyleProfileFile(root:dir).load(),update)
        XCTAssertThrowsError(try file.save(base,replacing:saved.revision))
    }
    func testNotebookPreservesJournalAndRestoresDrapingPhoto() throws {
        let url = dir.appendingPathComponent(LooksStore.filename), db = try LooksStore(url:url)
        let journal = UUID(), portrait = UUID(), jpeg = Data([255,216,123,255,217])
        let first = try db.change(db.load().revision,image:(journal,jpeg)) {
            $0.entries = [LookLog(kind:.photo,note:"Existing journal",photoID:journal)]
        }
        var n = ColourNotebook()
        n.favourites = ["#FFFFFF"]; n.tested = ["#235768"]; n.photoID = portrait
        n.wardrobe = [.init(id:UUID(),role:"Top",name:"My kurta",hex:"#FFFFFF")]
        let saved = try db.change(first.revision,image:(portrait,jpeg)) { $0.colourNotebook = n }
        let backup = dir.appendingPathComponent("copy.sqlite")
        try db.export(to:backup)
        let removed = try db.change(saved.revision) { $0.colourNotebook = nil }
        XCTAssertThrowsError(try db.photo(portrait)); XCTAssertEqual(try db.photo(journal),jpeg)
        XCTAssertThrowsError(try db.change(saved.revision) { $0.entries = [] })
        let restored = try db.restore(from:backup,expected:removed.revision)
        XCTAssertEqual(restored.data.entries,first.data.entries)
        XCTAssertEqual(try LooksStore(url:url).load().data.colourNotebook,n)
        XCTAssertEqual(try db.photo(portrait),jpeg)
    }
    func testPakistanWeatherStartsFromMonthAndKeepsSavedOverride() throws {
        XCTAssertEqual(ColourNotebook.initial(month:12).weather,"Winter")
        XCTAssertEqual(ColourNotebook.initial(month:5).weather,"Summer")
        XCTAssertEqual(ColourNotebook.initial(month:8).weather,"Monsoon")
        var n = ColourNotebook.initial(month:12); n.weather = "Summer"
        let decoded = try JSONDecoder().decode(ColourNotebook.self, from:JSONEncoder().encode(n))
        XCTAssertEqual(decoded.weather,"Summer")
    }
    func testInvalidNotebookCannotPartiallyCommit() throws {
        let db = try LooksStore(url:dir.appendingPathComponent(LooksStore.filename)), old = try db.load()
        var n = ColourNotebook()
        n.tested = ["bogus"]
        XCTAssertThrowsError(try db.change(old.revision){$0.colourNotebook = n})
        n.tested = []; n.capsule.count = 61; XCTAssertThrowsError(try n.validate())
        n.capsule.count = 5; n.outfits = [.init(id:UUID(),name:"Incomplete",harmony:"Tonal",colours:["Top":"#FFFFFF"],garments:[:])]
        XCTAssertThrowsError(try n.validate())
        XCTAssertEqual(try db.load().revision,old.revision)
    }
}
