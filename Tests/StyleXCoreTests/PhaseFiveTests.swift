import Foundation
import SQLite3
import XCTest
@testable import StyleXCore

final class PhaseFiveTests: XCTestCase {
    private var root: URL!
    private var store: LooksStore!
    private let jpeg = Data([255,216,255,217])

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:false)
        store = try LooksStore(url:root.appendingPathComponent("looks.sqlite"))
    }
    override func tearDownWithError() throws {
        store=nil
        try FileManager.default.removeItem(at:root)
    }
    private func garment() -> GarmentColourRecord {
        GarmentColourRecord(details:WardrobeItemDetails(),id:UUID(),role:"Top",name:"Owned top",hex:"#FFFFFF")
    }
    @discardableResult private func apply(_ cmd:WardrobeCommand,media:[WardrobeMedia]=[]) throws -> LooksSnapshot {
        try store.change(store.load().revision,wardrobeMedia:media){try WardrobeRules.apply(cmd,to:&$0)}
    }
    private func sql(_ file:URL,_ query:String) throws -> Int32 {
        var db:OpaquePointer?
        XCTAssertEqual(sqlite3_open(file.path,&db),SQLITE_OK)
        defer{sqlite3_close(db)}
        var stmt:OpaquePointer?
        XCTAssertEqual(sqlite3_prepare_v2(db,query,-1,&stmt,nil),SQLITE_OK)
        defer{sqlite3_finalize(stmt)}
        let code=sqlite3_step(stmt)
        XCTAssertTrue(code==SQLITE_ROW || code==SQLITE_DONE)
        return sqlite3_column_int(stmt,0)
    }
    func testOldNotebookRemainsVersionOneUntilFirstWardrobeWrite() throws {
        var old=garment();old.details=nil
        var book=ColourNotebook();book.favourites=["#010203"];book.wardrobe=[old]
        let before=try store.change(store.load().revision){$0.colourNotebook=book}
        let backup=root.appendingPathComponent("before.sqlite")
        try store.export(to:backup)
        XCTAssertEqual(try sql(store.url,"PRAGMA user_version"),1)
        let r=try LooksStore(url:store.url).load()
        XCTAssertNil(r.data.wardrobeLedger)
        XCTAssertEqual(r.revision,before.revision)
        XCTAssertEqual(old.resolvedDetails.category,"Tops")
        _=try apply(WardrobeCommand(op:"batch",ids:[old.id],status:"Washing",day:"2024-02-29"))
        XCTAssertEqual(try sql(store.url,"PRAGMA user_version"),2)
        let restored=try store.restore(from:backup,expected:store.load().revision)
        XCTAssertNil(restored.data.wardrobeLedger)
        XCTAssertEqual(restored.data.colourNotebook?.wardrobe.first?.id,old.id)
        XCTAssertEqual(restored.data.colourNotebook?.favourites,book.favourites)
    }
    func testThumbnailPreviewAndOptionalOriginalBackupRoundTrip() throws {
        var g=garment();let a=UUID(),b=UUID()
        g.details?.images=[b,a]
        let original=Data([137,80,78,71,13,10,26,10,99])
        try apply(WardrobeCommand(op:"item",item:g),media:[
            WardrobeMedia(id:a,thumbnail:jpeg,preview:jpeg,original:original,mime:"image/png"),
            WardrobeMedia(id:b,thumbnail:jpeg,preview:jpeg)])
        let backup=root.appendingPathComponent("copy.sqlite");try store.export(to:backup)
        try apply(WardrobeCommand(op:"deleteItem",id:g.id))
        XCTAssertEqual(try sql(store.url,"SELECT count(*) FROM wardrobe_media"),0)
        let r=try store.restore(from:backup,expected:store.load().revision)
        XCTAssertEqual(r.data.colourNotebook?.wardrobe.first?.details?.images,[b,a])
        XCTAssertEqual(try store.wardrobeImage(a,size:.original).data,original)
        XCTAssertEqual(try store.wardrobeImage(b,size:.thumbnail).data,jpeg)
        XCTAssertEqual(try store.wardrobeImage(a,size:.preview).mime,"image/jpeg")
        XCTAssertThrowsError(try store.wardrobeImage(b,size:.original))
        _=try sql(backup,"DELETE FROM wardrobe_media")
        XCTAssertThrowsError(try store.restore(from:backup,expected:r.revision))
        XCTAssertEqual(try store.load().revision,r.revision)
        XCTAssertEqual(try store.wardrobeImage(a,size:.original).data,original)
    }
    func testFailuresRollbackMetadataMediaAndMigration() throws {
        var g=garment();let id=UUID();g.details?.images=[id]
        let before=try store.load()
        XCTAssertThrowsError(try apply(WardrobeCommand(op:"item",item:g)))
        XCTAssertThrowsError(try apply(WardrobeCommand(op:"item",item:g),media:[WardrobeMedia(id:id,thumbnail:Data(),preview:jpeg)]))
        g.details?.measurements=["Chest":-1]
        XCTAssertThrowsError(try apply(WardrobeCommand(op:"item",item:g),media:[WardrobeMedia(id:id,thumbnail:jpeg,preview:jpeg)]))
        XCTAssertEqual(try sql(store.url,"PRAGMA user_version"),1)
        XCTAssertEqual(try store.load().revision,before.revision)
        g.details?.images=[];g.details?.measurements=[:]
        try apply(WardrobeCommand(op:"item",item:g))
        XCTAssertThrowsError(try store.change(before.revision){$0.colourNotebook=nil})
        XCTAssertEqual(try store.load().data.colourNotebook?.wardrobe.first?.id,g.id)
    }
    func testOlderModuleDeletionPreservesOutfitAndWearHistory() throws {
        let g=garment(),date="2026-04-13"
        try apply(WardrobeCommand(op:"item",item:g))
        let o=WardrobeOutfit(id:UUID(),name:"Campus",notes:"",favourite:true,pieces:[WardrobeSlot(slot:"Shirt or T-shirt",item:g.id)])
        try apply(WardrobeCommand(op:"outfit",outfit:o))
        let wear=WardrobeWear(id:UUID(),day:date,season:"Spring",title:o.name,outfit:o.id,items:[g.id])
        try apply(WardrobeCommand(op:"wear",wear:wear));try apply(WardrobeCommand(op:"wear",wear:wear))
        let r=try store.change(store.load().revision){$0.colourNotebook?.wardrobe=[]}
        XCTAssertEqual(r.data.wardrobeLedger?.wears,[wear])
        XCTAssertEqual(r.data.wardrobeLedger?.retired.first?.name,g.name)
        XCTAssertEqual(r.data.wardrobeLedger?.outfits,[o])
        try apply(WardrobeCommand(op:"deleteOutfit",id:o.id))
        XCTAssertNil(try store.load().data.wardrobeLedger?.wears.first?.outfit)
        try apply(WardrobeCommand(op:"deleteWear",id:wear.id))
        XCTAssertEqual(try store.load().data.wardrobeLedger?.retired,[])
    }
    func testLargeStoredWardrobeReopensWithLegacyAndDetailedRecords() throws {
        var notebook=ColourNotebook()
        for i in 0..<3000 {
            var g=garment();g.name="Garment "+String(i)
            if i%4==0 {g.details=nil} else {g.details?.tags=["University"]}
            notebook.wardrobe.append(g)
        }
        let saved=try store.change(store.load().revision){d in d.colourNotebook=notebook;d.wardrobeLedger=WardrobeLedger()}
        let reopened=try LooksStore(url:store.url,readOnly:true).load()
        XCTAssertEqual(reopened.revision,saved.revision)
        XCTAssertEqual(reopened.data.colourNotebook?.wardrobe,notebook.wardrobe)
        XCTAssertEqual(try sql(store.url,"SELECT count(*) FROM wardrobe_media"),0)
    }
    func testStableCollectionMembershipsAndCare() throws {
        var g=garment();let c=WardrobeLedger().collections[0]
        XCTAssertEqual(WardrobeLedger().collections,WardrobeLedger().collections)
        g.details?.collections=[c.id,WardrobeLedger().collections[1].id]
        try apply(WardrobeCommand(op:"item",item:g))
        var covered=c;covered.cover=g.id
        try apply(WardrobeCommand(op:"collection",collection:covered))
        XCTAssertThrowsError(try apply(WardrobeCommand(op:"batch",ids:[g.id],status:"Washing",day:"2025-02-29")))
        try apply(WardrobeCommand(op:"batch",ids:[g.id],status:"Washing",day:"2024-02-29",note:"Hostel wash"))
        try apply(WardrobeCommand(op:"deleteCollection",id:c.id))
        let saved=try XCTUnwrap(store.load().data.colourNotebook?.wardrobe.first?.details)
        XCTAssertEqual(saved.collections.count,1);XCTAssertEqual(saved.care.first?.text,"Washing · Hostel wash")
        XCTAssertEqual(saved.status,"Washing")
    }
}
