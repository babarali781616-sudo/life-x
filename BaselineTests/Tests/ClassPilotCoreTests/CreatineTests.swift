import XCTest
@testable import ClassPilotCore

final class CreatineTests: XCTestCase {
    let day = "2026-11-23"
    let next = "2026-11-24"
    func testSplitDosesAndIndependentPeople() throws {
        var d = DataSet()
        try d.record(Intake(personID: .baber, date: day, amountMg: 3000), replace: false)
        try d.record(Intake(personID: .baber, date: day, amountMg: 2000), replace: false)
        var ali = Intake(personID: .ali, date: day, amountMg: 4000)
        try d.record(ali, replace: false)
        try d.markSkipped(Skip(personID: .ali, date: next), replace: false)
        let b = PersonReport(d,.baber), a = PersonReport(d,.ali)
        XCTAssertEqual(b.summary(day...next).mg, 5000); XCTAssertEqual(b.summary(day...next).taken, 1)
        XCTAssertEqual(a.summary(day...next).mg, 4000); XCTAssertEqual(a.summary(day...next).taken, 1)
        XCTAssertEqual(a.state(next), .skipped); XCTAssertEqual(b.state(next), .blank)
        XCTAssertEqual(b.streak(asOf: next), 1); XCTAssertEqual(a.streak(asOf: next), 0)
        XCTAssertEqual(a.summary(day...next).skips, 1); XCTAssertEqual(b.summary(day...next).blanks, 1)
        ali.amountMg = 4500; try d.record(ali, replace: false)
        XCTAssertEqual(PersonReport(d,.ali).totals[day], 4500); XCTAssertEqual(PersonReport(d,.baber).totals[day], 5000)
        d.intakes.removeAll { $0.id == ali.id }
        XCTAssertEqual(PersonReport(d,.ali).state(day), .blank)
        XCTAssertEqual(PersonReport(d,.baber).streak(asOf: next), 1)
        try d.validate()
    }
    func testSkipConflictsRequireConsentBothWays() throws {
        var d = DataSet()
        let skip = Skip(personID: .ali, date: day)
        let dose = Intake(personID: .ali, date: day, amountMg: 2500)
        try d.markSkipped(skip, replace: false)
        XCTAssertThrowsError(try d.record(dose, replace: false)); XCTAssertEqual(d.skips, [skip])
        try d.record(dose, replace: true); XCTAssertTrue(d.skips.isEmpty)
        XCTAssertThrowsError(try d.markSkipped(skip, replace: false)); XCTAssertEqual(d.intakes, [dose])
        try d.markSkipped(skip, replace: true)
        XCTAssertTrue(d.intakes.isEmpty); XCTAssertEqual(d.skips, [skip])
        try d.markSkipped(skip, replace: false); XCTAssertEqual(d.skips.count, 1)
    }
    func testIdentityAndAmountValidation() throws {
        var d = DataSet()
        let dose = Intake(personID: .baber, date: day, amountMg: 1000)
        try d.record(dose, replace: false)
        XCTAssertThrowsError(try d.record(Intake(id: dose.id, personID: .ali, date: day, amountMg: 2000), replace: true))
        d.skips = [Skip(personID: .baber, date: day)]
        XCTAssertThrowsError(try d.validate())
        XCTAssertNil(d.profile(.baber).goalMg); XCTAssertNil(d.profile(.ali).goalMg)
        XCTAssertEqual(try Units.parse(".125", places: 3, label: "g"), 125)
        for value in ["0","-3","1.1234","NaN"] { XCTAssertThrowsError(try Units.parse(value, places: 3, label: "g", allowZero: false)) }
    }
    func testLocalMidnightTravelAndLeapDays() throws {
        let iso = ISO8601DateFormatter()
        let before = try XCTUnwrap(iso.date(from: "2026-11-22T18:59:00Z"))
        let after = try XCTUnwrap(iso.date(from: "2026-11-22T19:01:00Z"))
        let pk = try XCTUnwrap(TimeZone(identifier: "Asia/Karachi"))
        XCTAssertEqual(Day.key(before, zone: pk), "2026-11-22")
        let saved = Day.key(after, zone: pk)
        XCTAssertEqual(saved, day)
        let la = try XCTUnwrap(TimeZone(identifier: "America/Los_Angeles"))
        XCTAssertEqual(Day.key(try XCTUnwrap(Day.date(saved, zone: la)), zone: la), day)
        XCTAssertNil(Day.date("2026-02-30")); XCTAssertNil(Day.date("2026-4-05"))
        XCTAssertEqual(Day.offset("2024-02-28", 1), "2024-02-29")
        XCTAssertEqual(Day.count("2026-03-07","2026-03-09"), 3)
    }
    func testMissingTodayAndGaps() throws {
        var d = DataSet()
        for date in ["2026-11-20","2026-11-22",day] { try d.record(Intake(personID: .baber, date: date, amountMg: 12), replace: false) }
        let report = PersonReport(d,.baber)
        XCTAssertEqual(report.streak(asOf: next), 2)
        XCTAssertEqual(report.streak(asOf: "2026-11-25"), 0)
        XCTAssertEqual(report.summary(day...next).average, 12)
    }
}
