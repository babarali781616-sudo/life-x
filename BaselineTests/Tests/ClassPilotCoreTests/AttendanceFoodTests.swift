import XCTest
@testable import ClassPilotCore

final class AttendanceFoodTests: XCTestCase {
    func course(_ present: Int, _ missed: Int, _ bp: Int = 7500, _ planned: Int? = nil) -> Course {
        Course(name: "DSA", targetBP: bp, planned: planned, sessions:
            (0..<present).map { _ in Session(status: .present) } + (0..<missed).map { _ in Session(status: .missed) })
    }
    func testSafeNowAndSemesterAllowance() {
        let r = AttendanceReport(course(34, 6, 7500, 60))
        XCTAssertEqual(r.percent, 85); XCTAssertEqual(r.safe, 5); XCTAssertEqual(r.remaining, 20)
        XCTAssertEqual(r.required, 11); XCTAssertEqual(r.semesterMisses, 9)
    }
    func testImpossibleAndRecovery() {
        let r = AttendanceReport(course(2, 4, 7500, 8))
        XCTAssertEqual(r.recover, 10); XCTAssertEqual(r.required, 4)
        XCTAssertNil(r.semesterMisses); XCTAssertEqual(r.safe, 0)
        XCTAssertTrue(r.instruction.contains("impossible"))
    }
    func testBoundaries() {
        XCTAssertNil(AttendanceReport(course(0,0)).percent)
        XCTAssertEqual(AttendanceReport(course(3,1)).recover, 0)
        XCTAssertNil(AttendanceReport(course(9,1,10000)).recover)
        XCTAssertEqual(AttendanceReport(course(9,0,10000)).recover, 0)
        XCTAssertNil(AttendanceReport(course(4,1)).required)
        XCTAssertNil(AttendanceReport(course(4,1,7500,4)).remaining)
        XCTAssertEqual(AttendanceReport(course(0,2,0)).safe, 0)
    }
    func testExactBoundaryAcrossThresholds() {
        let targets = [2500,3333,5000,6675,7500,9000,9900]
        for h in 1...20 {
            for a in 0...h {
                for bp in targets {
                    let r = AttendanceReport(course(a,h-a,bp))
                    if !r.below {
                        XCTAssertGreaterThanOrEqual(a*10000, (h+r.safe)*bp)
                        XCTAssertLessThan(a*10000, (h+r.safe+1)*bp)
                    } else if let n = r.recover {
                        XCTAssertGreaterThanOrEqual((a+n)*10000, (h+n)*bp)
                        XCTAssertLessThan((a+n-1)*10000, (h+n-1)*bp)
                    }
                }
            }
        }
    }
    func testSameDaySessionsRemainIndependent() {
        var c = course(0,0)
        let one = Session(date: "2026-11-23")
        let two = Session(date: one.date, status: .missed)
        c.sessions = [one, two]
        XCTAssertEqual(AttendanceReport(c).percent, 50)
        var edited = two; edited.status = .present
        c.sessions.put(edited)
        XCTAssertEqual(AttendanceReport(c).percent, 100)
        c.sessions.removeAll { $0.id == one.id }
        XCTAssertEqual(AttendanceReport(c).held, 1)
    }
    func testMessOutsideAndSkipped() throws {
        var d = DataSet()
        let day = "2026-11-23"
        d.meals = [Meal(date: day, paisa: 10000), Meal(date: day, type: .lunch, source: .outside, paisa: 25000),
                   Meal(date: day, type: .dinner, status: .skipped, source: .none)]
        try d.validate()
        let r = FoodReport(records: d.meals)
        XCTAssertEqual(r.total, 35000); XCTAssertEqual(r.spend(.mess), 10000); XCTAssertEqual(r.spend(.outside), 25000)
        XCTAssertEqual(r.eaten, 2); XCTAssertEqual(r.skipped, 1); XCTAssertEqual(r.average, 17500)
        XCTAssertEqual(d.priceSuggestion(.outside), 25000); XCTAssertEqual(d.priceSuggestion(.mess), 10000)
    }
    func testMainMealDuplicateAndFreeRepeatRules() {
        var data = DataSet()
        let existing = Meal(date: "2026-11-23", type: .lunch)
        data.meals = [existing, Meal(date: existing.date, type: .snacks)]
        XCTAssertFalse(data.needsServingConfirmation(existing))
        XCTAssertTrue(data.needsServingConfirmation(Meal(date: existing.date, type: .lunch)))
        XCTAssertFalse(data.needsServingConfirmation(Meal(date: existing.date, type: .snacks)))
        XCTAssertFalse(data.needsServingConfirmation(Meal(date: "2026-11-24", type: .lunch)))
    }
    func testFreeMealAndMoneyPrecision() throws {
        var d = DataSet()
        d.meals = [Meal(paisa: 0)]
        try d.validate()
        XCTAssertEqual(FoodReport(records: d.meals).eaten, 1)
        XCTAssertEqual(try Units.parse("12.05", places: 2, label: "Rs"), 1205)
        XCTAssertEqual(Units.money(1205), "Rs 12.05")
        for invalid in ["NaN","-1","3.005","1e3",""] {
            XCTAssertThrowsError(try Units.parse(invalid, places: 2, label: "Rs"))
        }
        d.meals[0].status = .skipped
        XCTAssertThrowsError(try d.validate())
    }
}
