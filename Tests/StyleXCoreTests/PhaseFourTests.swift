import Foundation
import XCTest
@testable import StyleXCore

final class PhaseFourTests: XCTestCase {
    func testPhaseThreeRecordsOpenWithoutWritesOrPreferenceReplacement() throws {
        var old=StyleProfile()
        old.styles=["Classic Menswear","Smart casual"]
        let p=try JSONDecoder().decode(StyleProfile.self,from:JSONEncoder().encode(old))
        XCTAssertEqual(p.styles,old.styles); XCTAssertTrue(StyleProfile().styles.contains("Quiet Luxury"))
        var d=LooksData()
        var n=ColourNotebook()
        n.favourites=["#AABBCC"]; d.colourNotebook=n
        let bytes=try JSONEncoder().encode(d)
        XCTAssertFalse(String(decoding:bytes,as:UTF8.self).contains("seasonalSettings"))
        let restored=try JSONDecoder().decode(LooksData.self,from:bytes)
        XCTAssertNil(restored.seasonalSettings);XCTAssertEqual(restored.colourNotebook?.favourites,["#AABBCC"])
        XCTAssertNil(restored.colourNotebook?.capsule.laundryDays)
    }
    func testWeatherValidationBoundariesAndCityReading() throws {
        for month in 1...12 { try SeasonalSettings.initial(month:month).validate() }
        var s=SeasonalSettings();s.temperature=60;try s.validate()
        s.thresholds=[4,12,20,20,36];XCTAssertThrowsError(try s.validate())
        s=SeasonalSettings();s.humidity=101;XCTAssertThrowsError(try s.validate())
        let json=Data(#"{"current":{"temperature_2m":30.5,"relative_humidity_2m":76,"precipitation":3,"wind_speed_10m":21}}"#.utf8)
        let r=try SeasonalWeather.observation(json)
        XCTAssertEqual(r["rain"] as? String,"Steady rain"); XCTAssertEqual(r["temperature"] as? Double,30.5)
        XCTAssertThrowsError(try SeasonalWeather.observation(Data("{}".utf8)))
    }
    func testElevenSeasonalCardsShareOriginalMeasuredFields() throws {
        var p=StyleProfile();p[.chest]=96
        for purpose in SeasonalTailorRequest.purposes {
            var req=SeasonalTailorRequest(purpose:purpose,fabric:"Linen",weight:"Light",fit:"Tailored",layering:"Single layer",numbers:[:])
            let c=try req.card(profile:p)
            XCTAssertTrue(c.text.contains(purpose));XCTAssertTrue(c.text.contains("پہن"));XCTAssertTrue(c.text.contains("Confirm at fitting"))
            if c.garment == .shirt {req.numbers=["Chest":103];XCTAssertTrue(try req.card(profile:p).text.contains("7.00 cm"))}
            req.numbers=["Unlisted":10];XCTAssertThrowsError(try req.card(profile:p))
        }
    }
    func testSeasonalNotebookReopenBackupRestoreAndOptimisticLocking() throws {
        let root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:false)
        defer {try? FileManager.default.removeItem(at:root)}
        let url=root.appendingPathComponent("LooksX.sqlite"),backup=root.appendingPathComponent("backup.sqlite")
        let disk=try LooksStore(url:url),first=try disk.load()
        let saved=try disk.change(first.revision){d in
            var n=ColourNotebook();n.favourites=["#123456"];n.capsule.laundryDays=7
            let meta=SeasonalOutfitDetails(template:"summer-1",season:"Summer",occasion:"University",fit:"Regular",explanation:"Airy shirt",fabrics:["Top":"Linen"],low:22,high:35)
            n.outfits=[OutfitColourRecord(id:UUID(),name:"Campus",seasonal:meta,harmony:"Neutral-based",colours:Dictionary(uniqueKeysWithValues:ColourNotebook.roles.map{($0,"#123456")}),garments:["Top":"Linen shirt"])]
            d.colourNotebook=n;d.seasonalSettings=SeasonalSettings.initial(month:5);d.record(.fit,"Previous journal")
        }
        XCTAssertThrowsError(try disk.change(first.revision){$0.seasonalSettings=nil})
        XCTAssertEqual(try LooksStore(url:url).load().data,saved.data)
        try disk.export(to:backup)
        let changed=try disk.change(saved.revision){$0.colourNotebook=nil}
        XCTAssertEqual(try disk.restore(from:backup,expected:changed.revision).data,saved.data)
        let current=try disk.load()
        XCTAssertThrowsError(try disk.change(current.revision){$0.colourNotebook?.capsule.laundryDays=0})
        XCTAssertEqual(try disk.load().revision,current.revision)
    }
}
