import Foundation
import XCTest
@testable import StyleXCore

final class PhaseSevenTests:XCTestCase {
    func testOlderNotebookOpensWithoutRadarAndPreservesPriorFields() throws {
        var old=LooksData();old.hairline="My saved observation";old.stylistBook=StylistBook()
        let data=try JSONEncoder().encode(old)
        XCTAssertNil(try JSONDecoder().decode(LooksData.self,from:data).fashionRadar)
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true);defer{try? FileManager.default.removeItem(at:folder)}
        let url=folder.appendingPathComponent("live.sqlite"),db=try LooksStore(url:url)
        let previous=try db.change(db.load().revision){$0=old}
        var current=try db.change(previous.revision){$0.fashionRadar=FashionRadar.initial()}
        XCTAssertEqual(old.stylistBook,current.data.stylistBook);XCTAssertEqual(old.hairline,current.data.hairline)
        XCTAssertThrowsError(try db.change(previous.revision){$0.fashionRadar=nil})
        let pic=UUID(),bytes=Data([0xff,0xd8,0xff,0xd9]),ref=MoodboardItem(id:UUID(),title:"Own photo",note:"local",tags:["linen"],colours:["#EEEEEE"],photo:pic)
        current=try db.change(current.revision,image:(pic,bytes)){$0.fashionRadar!.journal.boards[0].items=[ref]}
        let restarted=try LooksStore(url:url);XCTAssertEqual(try restarted.load().data,current.data)
        let backup=folder.appendingPathComponent("backup.sqlite");try db.export(to:backup)
        let cleared=try db.change(current.revision){$0.fashionRadar=nil}
        XCTAssertThrowsError(try db.photo(pic));let restored=try db.restore(from:backup,expected:cleared.revision)
        XCTAssertEqual(restored.data,current.data);XCTAssertEqual(try db.photo(pic),bytes)
    }
    func testSourceAndClassificationIntegrity() throws {
        let baseline=FashionRadar.initial();try baseline.validate()
        XCTAssertEqual(baseline.trends.count,12);XCTAssertEqual(baseline.journal.boards.count,10)
        XCTAssertNil(baseline.lastSuccess);XCTAssertEqual(baseline.journal.preferences.notifications,"Off")
        let show=baseline.trends[1].evidence[0];XCTAssertEqual(show.published,"2026-06-21");XCTAssertEqual(show.year,2027)
        var r=baseline,t=r.trends[1];t.evidence=[show];XCTAssertThrowsError(try r.review(t))
        t.evidence[0].id=UUID();t.evidence[0].url="https://example.org/research";t.evidence[0].classification="Declining Trend";t.evidence[0].kind="Comparative research"
        try r.review(t);XCTAssertEqual(r.trends.count,baseline.trends.count);XCTAssertTrue(r.history.last!.detail.contains("→"))
        for bad in ["javascript:alert(1)","https://127.0.0.1/x","https://a:b@example.org/doc","http://example.org"]{XCTAssertFalse(FashionRadar.link(bad))}
        for bad in ["2028-02-31","","2027-13-01"]{XCTAssertFalse(FashionRadar.validDay(bad))}
        r.journal.bookmarks=[UUID()];XCTAssertThrowsError(try r.validate())
    }
    func testIncomingRSSIsScopedBoundedAndReviewedSeparately() throws {
        let rss="<rss><channel><item><title><![CDATA[Sample <text>]]></title><link>https://www.theguardian.com/fashion/2025/a</link><pubDate>Thu, 03 Apr 2025 10:00:00 GMT</pubDate></item></channel></rss>"
        let results=try RadarFeed.parse(Data(rss.utf8));XCTAssertEqual(results.count,1);XCTAssertEqual(results[0].title,"Sample <text>")
        var r=FashionRadar.initial();try r.merge(results+results);XCTAssertEqual(r.inbox.count,1);XCTAssertEqual(r.trends.count,12)
        try r.merge(results);XCTAssertEqual(r.history.last?.duplicateCount,1)
        let before=r.lastSuccess;XCTAssertThrowsError(try r.merge([]));r.log("Feed failed","Offline");XCTAssertEqual(r.lastSuccess,before)
        for s in ["<html>unavailable</html>",rss.replacingOccurrences(of:"www.theguardian.com",with:"example.org"),"<!DOCTYPE a>"+rss] {XCTAssertThrowsError(try RadarFeed.parse(Data(s.utf8)))}
    }
    func testNotificationCadenceCoalescesCategoriesAndCanBeDisabled() {
        var r=FashionRadar.initial()
        r.enqueueAlerts(["Pakistani clothing"]);XCTAssertFalse(r.digestDue())
        r.journal.preferences.notifications="Weekly";r.journal.preferences.categories=["Pakistani clothing","Colour discoveries"]
        r.enqueueAlerts(["Pakistani clothing","Relevant menswear"]);r.enqueueAlerts(["Colour discoveries","Pakistani clothing"])
        XCTAssertEqual(Set(r.pendingAlerts ?? []),["Pakistani clothing","Colour discoveries"]);XCTAssertTrue(r.digestDue())
        let now=Date();r.lastNotification=FashionRadar.stamp(now)
        XCTAssertFalse(r.digestDue(at:now.addingTimeInterval(86400)));XCTAssertTrue(r.digestDue(at:now.addingTimeInterval(8*86400)))
        r.journal.preferences.notifications="Off";r.enqueueAlerts([]);XCTAssertFalse(r.digestDue());XCTAssertEqual(r.pendingAlerts,[])
    }
    func testManualReverificationPreservesSourceAndCollectionDates() throws {
        var r=FashionRadar.initial();let before=r.trends[0].evidence[0]
        try r.recheck(before.id);XCTAssertEqual(r.trends[0].evidence[0].published,before.published);XCTAssertEqual(r.trends[0].evidence[0].shown,before.shown)
        XCTAssertEqual(r.history.last?.outcome,"Source rechecked");XCTAssertNil(r.lastSuccess)
    }
    func testPlanningWeightsPhotosAndGarmentReferences() throws {
        var r=FashionRadar.initial();r.journal.preferences.allocation=[70,20,20];XCTAssertThrowsError(try r.validate())
        r.journal.preferences=RadarPreferences();r.journal.preferences.weights=Array(repeating:0,count:11);XCTAssertThrowsError(try r.validate())
        r.journal.preferences=RadarPreferences();var j=r.journal
        j.plans=[SeasonalWardrobePlan(id:UUID(),period:"Summer 2027",name:"Shirt",advice:"Try on",garments:[UUID()],evidence:[])]
        XCTAssertThrowsError(try r.checkNewGarments(j,wardrobe:[]))
        j.plans[0].garments=[];j.plans[0].evidence=[UUID()];r.journal=j;XCTAssertThrowsError(try r.validate())
    }
}
