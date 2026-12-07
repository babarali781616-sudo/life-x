import XCTest
import Foundation
@testable import StyleXCore

final class PhaseSixTests:XCTestCase {
    private func card(_ g:GarmentColourRecord)->StylistCard {
        let p=StylistPiece(item:g.id,slot:"Shirt or T-shirt",name:g.name,hex:g.hex,previewHex:"#394E48",width:105,length:96)
        let facts=StylistBook.keys.map{StylistFactor(key:$0,reason:"Recorded comparison",value:60,weight:3)}
        return StylistCard(id:UUID(),type:"Outfit",summary:"Campus",season:"Winter",occasion:"University",style:"Minimalist",fit:"Regular",fabric:"Linen",pieces:[p],purchases:[],palette:[p.previewHex],grooming:["Soft rectangular"],uncertainty:["Try outdoors"],factors:facts,alternatives:[])
    }
    private var g:GarmentColourRecord {GarmentColourRecord(details:WardrobeItemDetails(),id:UUID(),role:"Top",name:"Shirt",hex:"#FFFFFF")}
    func testReferencesRejectInventionDirtyAndReplacementOfExistingSnapshot() throws {
        var g=self.g;let c=card(g);var b=StylistBook();b.cards=[c];b.saved=[c.id]
        try b.validateNewReferences(replacing:nil,wardrobe:[g])
        XCTAssertThrowsError(try b.validateNewReferences(replacing:nil,wardrobe:[]))
        g.details?.status="Drying";XCTAssertThrowsError(try b.validateNewReferences(replacing:nil,wardrobe:[g]))
        try b.validateNewReferences(replacing:b,wardrobe:[])
        let old=b;b.cards[0].summary="Modified immutable card"
        XCTAssertThrowsError(try b.validateNewReferences(replacing:old,wardrobe:[g]))
    }
    func testStructuredValidationRejectsDanglingSiblingsAndInvalidWeights() throws {
        var b=StylistBook();let c=card(g);b.cards=[c];b.cards[0].alternatives=[UUID()]
        XCTAssertThrowsError(try b.validate());b.cards[0].alternatives=[];b.preferences.weights["Fit"]=8
        XCTAssertThrowsError(try b.validate());b.preferences=StylistPreferences()
        b.cards[0].pieces[0].previewHex="javascript";XCTAssertThrowsError(try b.validate())
        b.cards=[c];b.chats=[StylistChat(id:UUID(),name:"Campus",turns:[StylistTurn(id:UUID(),question:"Today?",answer:"Compare the outfit.",language:"Other",cards:[c.id])])]
        XCTAssertThrowsError(try b.validate())
    }
    func testOldNotebookAndSavedStyleChoices() throws {
        let bytes=try JSONEncoder().encode(LooksData());XCTAssertFalse(String(decoding:bytes,as:UTF8.self).contains("stylistBook"))
        let old=try JSONDecoder().decode(LooksData.self,from:bytes);XCTAssertNil(old.stylistBook)
        var profile=StyleProfile();profile.styles=["Old Money"];profile.faceShape="Oval"
        var d=old;d.selected["Hairstyle Studio"]="Saved texture";d.texture="Wavy"
        let v=try ColourViewState.state(StyleSnapshot(profile:profile,revision:nil),LooksSnapshot(revision:UUID(),data:d),dark:false,glass:0.5,solid:false,reduceMotion:true,wardrobe:true,stylist:true)
        XCTAssertEqual((v["profile"] as? [String:Any])?["styles"] as? [String],["Old Money"])
        XCTAssertEqual((v["groom"] as? [String:Any])?["texture"] as? String,"Wavy")
    }
    func testAtomicPhotoBackupRestoreAndHistoricalCard() throws {
        let r=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:r,withIntermediateDirectories:false);defer{try? FileManager.default.removeItem(at:r)}
        let db=try LooksStore(url:r.appendingPathComponent("notebook")),g=self.g,c=card(g),id=UUID(),jpeg=Data([255,216,255,217])
        var b=StylistBook();b.cards=[c];b.saved=[c.id];b.study=StylistStudy(photo:id,attributes:Dictionary(uniqueKeysWithValues:StylistBook.attributes.map{($0,"Review")}))
        let v=try db.change(db.load().revision,image:(id,jpeg)){d in var n=ColourNotebook();n.wardrobe=[g];d.colourNotebook=n;d.stylistBook=b}
        let path=r.appendingPathComponent("backup");try db.export(to:path)
        _=try db.change(v.revision){$0.colourNotebook?.wardrobe=[];$0.stylistBook?.study=nil}
        XCTAssertThrowsError(try db.photo(id));XCTAssertEqual(try db.load().data.stylistBook?.cards.first?.pieces.first?.name,g.name)
        let restored=try db.restore(from:path,expected:db.load().revision)
        XCTAssertEqual(restored.data.stylistBook,b);XCTAssertEqual(try db.photo(id),jpeg)
        XCTAssertThrowsError(try db.change(v.revision){$0.stylistBook=nil})
        XCTAssertEqual(try db.load().revision,restored.revision)
    }
}
