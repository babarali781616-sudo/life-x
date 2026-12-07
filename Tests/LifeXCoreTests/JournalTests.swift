import XCTest
@testable import LifeXCore
final class JournalTests:XCTestCase {
    private var cal:Calendar { CalendarPolicy.calendar(timeZone:TimeZone(identifier:"Asia/Karachi")!) }
    func testJournalRoundTripAndEdit() throws {
        let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString);try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? FileManager.default.removeItem(at:dir)}
        let file=JournalFile(url:dir.appendingPathComponent("journal.json"),calendar:cal);var j=try file.load();XCTAssertTrue(j.studies.isEmpty)
        var e=StudyEntry(day:"2026-11-26",minutes:60,room:"Lab");j.put(e);try file.save(j);e.minutes=90;j.put(e);try file.save(j);XCTAssertEqual(try file.load().minutes("2026-11-26"),90);XCTAssertEqual(try file.load().studies.count,1);j.studies.removeAll();try file.save(j);XCTAssertTrue(try file.load().studies.isEmpty)
    }
    func testRejectInvalidDateAndMinutes() throws { var j=LifeJournal();j.put(.init(day:"2026-02-31",minutes:10));XCTAssertThrowsError(try j.validate(calendar:cal));j.studies=[.init(day:"2026-11-26",minutes:0)];XCTAssertThrowsError(try j.validate(calendar:cal));j.studies=[.init(day:"2026-11-26",minutes:800),.init(day:"2026-11-26",minutes:800)];XCTAssertThrowsError(try j.validate(calendar:cal)) }
    func testSubscriptionHistory() throws { var j=LifeJournal();j.subscriptions=[.init(plan:"MAX",start:"2026-11-24",end:"2027-11-24"),.init(plan:"MAX",start:"2027-11-24",end:"2028-11-24")];try j.validate(calendar:cal);j.subscriptions[1].start="2027-11-23";XCTAssertThrowsError(try j.validate(calendar:cal)) }
    func testDateOverridesRemainDistinct() throws { var j=LifeJournal();j.overrides["2026-11-26"]=Timetable.defaults(weekend:false);j.overrides["2026-11-28"]=Timetable.defaults(weekend:true);try j.validate(calendar:cal);XCTAssertEqual(try Timetable.totals(j.overrides["2026-11-26"]!)[.thm],195);XCTAssertEqual(try Timetable.totals(j.overrides["2026-11-28"]!)[.thm],420) }
    func testCorruptJournalNotReset() throws { let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString);try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? FileManager.default.removeItem(at:dir)};let url=dir.appendingPathComponent("j.json");let corrupt=Data("bad data".utf8);try corrupt.write(to:url);XCTAssertThrowsError(try JournalFile(url:url,calendar:cal).load());XCTAssertEqual(try Data(contentsOf:url),corrupt) }
}
