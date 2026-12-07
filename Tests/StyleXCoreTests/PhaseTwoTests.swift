import Foundation
import XCTest
import SQLite3
@testable import StyleXCore

final class PhaseTwoTests: XCTestCase {
    private var root: URL!
    override func setUpWithError() throws {
        root=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:false)
    }
    override func tearDownWithError() throws { try FileManager.default.removeItem(at:root) }
    private func disk() throws -> LooksStore { try LooksStore(url:root.appendingPathComponent(LooksStore.filename)) }
    private func fixture(_ chest: Double,_ waist: Double,_ hips: Double) -> StyleProfile {
        var p=StyleProfile(); p[.chest]=chest; p[.waist]=waist; p[.hips]=hips; return p
    }
    func testBodyHeuristicsUnknownsAndManualOverride() {
        XCTAssertNil(BodyReading.assess(StyleProfile()).contour)
        for (c,w,h,shape) in [(108.0,82.0,100.0,BodyContour.trapezoid),(100,96,100,.rectangle),(90,85,105,.triangle),(119,82,100,.inverted),(98,114,102,.oval)] {
            var p=fixture(c,w,h); XCTAssertEqual(p.fitShape,shape.rawValue)
            p.automaticShape=false; p.bodyShape="Rectangle"; XCTAssertEqual(p.fitShape,"Rectangle")
        }
        var p=fixture(108,82,100); p[.shoulders]=40; XCTAssertEqual(BodyReading.assess(p).contour,.trapezoid)
    }
    func testUnitsAndGarmentComparison() throws {
        XCTAssertEqual(LengthUnit.inch.toCM(20),50.8,accuracy:0.000001)
        XCTAssertEqual(LengthUnit.inch.fromCM(86.36),34,accuracy:0.000001)
        let p=fixture(96,81,99)
        for g in TailorGarment.allCases {
            let card=try TailorRules.card(g,profile:p,numbers:["Waist":86],unit:.cm)
            XCTAssertTrue(card.text.contains("5.00 cm")); XCTAssertTrue(card.text.contains("ناپ"))
            XCTAssertTrue(card.text.contains(g.instructions.0)); XCTAssertTrue(card.text.contains(g.instructions.1))
        }
        XCTAssertThrowsError(try TailorRules.card(.shirt,profile:p,numbers:["Inseam":85],unit:.cm))
        XCTAssertThrowsError(try TailorRules.card(.shirt,profile:p,numbers:["Chest":Double.nan],unit:.cm))
        XCTAssertTrue(try TailorRules.card(.kurta,profile:StyleProfile(),numbers:[:],unit:.inch).text.contains("Unmeasured"))
    }
    func testPhaseOneDocumentLoadsAndMeasurementHistoryIsAtomic() throws {
        let file=StyleProfileFile(root:root)
        let seed=try file.save(StyleProfile(),replacing:nil)
        let url=root.appendingPathComponent(StyleProfileFile.filename)
        var raw=try JSONSerialization.jsonObject(with:Data(contentsOf:url)) as! [String:Any]
        var p=raw["profile"] as! [String:Any]
        p.removeValue(forKey:"measurementHistory"); p.removeValue(forKey:"automaticShape")
        p["name"]="Existing person"; raw["profile"]=p
        try JSONSerialization.data(withJSONObject:raw).write(to:url)
        let prior=try file.load(); XCTAssertEqual(prior.profile.name,"Existing person"); XCTAssertNil(prior.profile.measurementHistory)
        var edited=prior.profile; edited[.chest]=99
        let updated=try file.save(edited,replacing:seed.revision)
        XCTAssertEqual(updated.profile.measurementHistory?.map(\.values),[["chest":99]])
        XCTAssertThrowsError(try file.save(prior.profile,replacing:seed.revision))
        let restored=try file.save(prior.profile,replacing:updated.revision,restoring:true)
        XCTAssertNil(restored.profile.measurementHistory)
        XCTAssertThrowsError(try file.erase(revision:seed.revision))
        try file.erase(revision:restored.revision); XCTAssertNil(try file.load().revision)
        XCTAssertFalse(FileManager.default.fileExists(atPath:root.appendingPathComponent(StyleProfileFile.previousFilename).path))
    }
    func testOfflineFaceEstimateAndStylingCatalog() throws {
        func points(_ f:Double,_ c:Double,_ j:Double,_ length:Double)->[FacePoint] {
            [FacePoint(x:100-f/2,y:25),FacePoint(x:100+f/2,y:25),FacePoint(x:100-c/2,y:57),FacePoint(x:100+c/2,y:57),FacePoint(x:100-j/2,y:91),FacePoint(x:100+j/2,y:91),FacePoint(x:100,y:0),FacePoint(x:100,y:length)]
        }
        for (f,c,j,l,a,p,name) in [(85.0,100.0,80.0,140.0,false,true,"Diamond"),(100,99,81,140,false,true,"Heart"),(80,90,104,140,true,false,"Triangle"),(98,100,98,156,true,false,"Rectangle"),(98,100,97,151,false,false,"Oval"),(98,100,98,123,true,false,"Square"),(97,100,97,121,false,false,"Round")] {
            XCTAssertEqual(try FaceRules.estimate(points:points(f,c,j,l),angularJaw:a,pointedChin:p).0,name)
            XCTAssertFalse(FaceRules.styling(name).isEmpty)
        }
        XCTAssertThrowsError(try FaceRules.estimate(points:[],angularJaw:false,pointedChin:false))
    }
    func testRecommendationsRespondToStylesHairAndSeason() {
        var p=StyleProfile()
        XCTAssertEqual(FitLibrary.suggested(.shirts,profile:p,weather:.summer),"Linen shirt")
        XCTAssertEqual(FitLibrary.suggested(.shirts,profile:p,weather:.mild),"Tailored fit")
        p.occasions=["Weddings"]; XCTAssertEqual(FitLibrary.suggested(.trousers,profile:p,weather:.summer),"Formal trousers")
        XCTAssertEqual([FitFamily.shirts,.tees,.trousers].map {FitLibrary.items($0).count},[9,7,10])
        let d=LooksData()
        XCTAssertEqual(LooksLibrary.ranked(LooksLibrary.hair,for:LooksLibrary.hairTags(p,d))[0].name,"Textured French crop")
        XCTAssertEqual(LooksLibrary.ranked(LooksLibrary.eyewear,for:["Diamond"]).prefix(2).map(\.name),["Soft rectangular","Browline"])
        XCTAssertEqual(Set(FitWeather.allCases.map(\.advice)).count,5)
    }
    func testPlateCommandsAreCompleteForEveryGallery() throws {
        var plates=BodyContour.allCases.flatMap { b in StyleQuantity.measurements.map { StylePlate.body(b.rawValue,$0.rawValue) } }
        plates += FaceRules.shapes.map(StylePlate.face)
        plates += LooksLibrary.hair.flatMap { cut in ["Front","Side","Back"].map { StylePlate.hair(cut.name,$0) } }
        plates += LooksLibrary.beard.map { .beard($0.name,"Neckline") }
        plates += LooksLibrary.eyewear.map { .glasses($0.name,"Matte brown") }
        plates += LooksLibrary.hygiene.map { .grooming($0.0) }
        plates += FitFamily.allCases.flatMap { f in FitLibrary.items(f).map { .fit(f,$0,FitLibrary.checkpoints(f)[0].0) } }
        let arity=["M":2,"L":2,"Q":4,"Z":0]
        for plate in plates {
            XCTAssertFalse(plate.marks.isEmpty)
            for mark in plate.marks {
                let tokens=mark.d.split(separator:" "); var i=0
                while i<tokens.count {
                    let n=try XCTUnwrap(arity[String(tokens[i])]); i+=1
                    XCTAssertLessThanOrEqual(i+n,tokens.count)
                    for x in tokens[i..<(i+n)] { XCTAssertNotNil(Double(x)) }
                    i+=n
                }
            }
        }
    }
    func testRoutinesDailyWeeklyMonthlyAndPause() throws {
        var c=Calendar(identifier:.gregorian); c.timeZone=TimeZone(secondsFromGMT:0)!
        func day(_ n:Int)->Date { c.date(from:DateComponents(year:2026,month:12,day:n,hour:12))! }
        XCTAssertEqual(RoutinePeriod.weekly.bucket(day(1),calendar:c),RoutinePeriod.weekly.bucket(day(6),calendar:c))
        XCTAssertNotEqual(RoutinePeriod.weekly.bucket(day(6),calendar:c),RoutinePeriod.weekly.bucket(day(7),calendar:c))
        XCTAssertEqual(RoutinePeriod.monthly.bucket(day(1),calendar:c),RoutinePeriod.monthly.bucket(day(25),calendar:c))
        var d=LooksData(); let task=d.tasks[0]
        try d.setDone(task,date:day(1),done:true); XCTAssertTrue(d.completed(task,on:day(1))); XCTAssertFalse(d.completed(task,on:day(2)))
        d.paused=true; XCTAssertThrowsError(try d.setDone(task,date:day(1),done:false))
        d.record(.grooming,"paused"); XCTAssertTrue(d.entries.isEmpty)
        d.removeTask(task.id); XCTAssertTrue(d.checks.isEmpty)
    }
    func testNotebookReopenAndDuplicateLinkProtection() throws {
        let db=try disk(), start=try db.load()
        let saved=try db.change(start.revision) { d in
            try d.setDone(d.tasks[0],date:Date(),done:true)
            d.priorities=["Fit"]; d.spendingLimit=4000; d.supplies=[LookSupply(name:"My quoted item",kind:.comb,pricePKR:250)]
            d.tasks[1].disciplineID="weekday-1"
        }
        XCTAssertEqual(try disk().load().data,saved.data)
        XCTAssertThrowsError(try db.change(start.revision){ $0.supplies=[] })
        XCTAssertThrowsError(try db.change(saved.revision){ $0.tasks[2].disciplineID="weekday-1" })
        XCTAssertEqual(try db.load().revision,saved.revision)
    }
    func testPhotoBackupRestoreDeletionAndTransactionalRollback() throws {
        let db=try disk(), start=try db.load(), pid=UUID()
        let jpeg=Data([0xff,0xd8,1,2,3,0xff,0xd9])
        let saved=try db.change(start.revision,image:(pid,jpeg)) { d in
            d.entries.append(LookLog(kind:.photo,note:"Synthetic photo",photoView:"Front",photoID:pid))
        }
        XCTAssertEqual(try db.photo(pid),jpeg)
        let other=root.appendingPathComponent("private-backup.sqlite")
        try db.export(to:other)
        let blank=try db.change(saved.revision) { $0=LooksData() }
        XCTAssertThrowsError(try db.photo(pid))
        let restored=try db.restore(from:other,expected:blank.revision)
        XCTAssertEqual(restored.data,saved.data); XCTAssertEqual(try disk().photo(pid),jpeg)
        let bad=UUID()
        XCTAssertThrowsError(try db.change(restored.revision,image:(bad,Data([1]))){ $0.entries.append(LookLog(kind:.photo,note:"",photoID:bad)) })
        XCTAssertEqual(try db.load().revision,restored.revision)
        let entries=try FileManager.default.contentsOfDirectory(atPath:root.path)
        XCTAssertEqual(Set(entries),[LooksStore.filename,"private-backup.sqlite"])
        XCTAssertThrowsError(try db.export(to:db.url))
    }
    func testRejectOtherStoresAndPreserveLegacyFiles() throws {
        let unrelated=root.appendingPathComponent("ClassPilot.sqlite")
        try Data("Original fixture".utf8).write(to:unrelated)
        let db=try disk(), s=try db.load()
        XCTAssertThrowsError(try db.restore(from:unrelated,expected:s.revision))
        XCTAssertEqual(try db.load().revision,s.revision)
        XCTAssertEqual(try Data(contentsOf:unrelated),Data("Original fixture".utf8))
        let link=root.appendingPathComponent("link.sqlite")
        try FileManager.default.createSymbolicLink(at:link,withDestinationURL:unrelated)
        XCTAssertThrowsError(try LooksStore(url:link))
    }
}
