import XCTest
@testable import SuiteCore

final class SuiteCoreTests: XCTestCase {
    func day(_ text: String) -> Date { Day.date(text) }
    func testPlansAndMealWeights() throws {
        let train = day("2026-11-16"), rest = day("2026-11-22")
        for (date,atta,ghee,banana) in [(train,400.0,21.0,354.0),(rest,300.0,10.0,295.0)] {
            let portions = Seed.meals.flatMap { Seed.portions(meal:$0,date:date) }
            func amount(_ id:String) -> Double { portions.filter { $0.0 == id }.reduce(0) { $0 + $1.1 } }
            XCTAssertEqual(amount("atta"),atta); XCTAssertEqual(amount("ghee"),ghee); XCTAssertEqual(amount("banana"),banana)
            XCTAssertEqual(amount("dahi"),300); XCTAssertEqual(amount("dal"),50)
        }
        XCTAssertTrue(Seed.workout(rest).1.isEmpty)
        XCTAssertEqual(Seed.workout(train).0,"Push")
        XCTAssertEqual(Seed.tasks.filter { !$0.weekend && $0.category == "Deep Focus" }.count,5)
        XCTAssertEqual(Seed.tasks.filter { $0.weekend && $0.category == "Deep Focus" }.count,5)
        for weekend in [false,true] { XCTAssertEqual(Seed.tasks.filter { $0.weekend == weekend }.reduce(0) { $0 + $1.minutes },1440) }
        try AppData().validate()
    }
    func testRankDeduplicatesAndUndo() {
        var data = AppData(); let id = data.tasks.first!.id
        data.checks["2026-11-16"] = [id,id]
        XCTAssertEqual(data.xp,5)
        data.restDays = ["2026-11-22","2026-11-22"]
        XCTAssertEqual(data.xp,35)
        data.checks.removeAll(); XCTAssertEqual(data.xp,30)
    }
    func testFoodScalingSnapshotAndSharedMealCheck() {
        var data = AppData(); let food = data.foods.first!
        data.foodLogs = [FoodLog(day:"2026-11-16",meal:"Breakfast",food:food,grams:50)]
        XCTAssertEqual(data.totals("2026-11-16").kcal,food.kcal/2,accuracy:0.001)
        data.foods[0].kcal = 999
        XCTAssertEqual(data.totals("2026-11-16").kcal,food.kcal/2,accuracy:0.001)
        XCTAssertTrue(data.isDone(data.tasks.first { $0.meal == "Breakfast" }!,day:"2026-11-16"))
    }
    func testInvalidDataRejected() {
        var data = AppData(); data.preferences.bodyWeight = -.infinity
        XCTAssertThrowsError(try data.validate())
        data = AppData(); data.foodLogs = [FoodLog(day:"2026-11-16",meal:"Lunch",food:data.foods[0],grams:-10)]
        XCTAssertThrowsError(try data.validate())
        XCTAssertFalse(Day.valid("2026-02-31"))
    }
    func testDatabaseTwoConnectionsRollbackAndRoundtrip() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:dir) }
        let url = dir.appendingPathComponent("test.sqlite")
        let a = try Database(url:url), b = try Database(url:url)
        _ = try a.update { $0.restDays.append("2026-11-22") }
        _ = try b.update { $0.weights.append(WeightLog(day:"2026-11-16",kg:60)) }
        let combined = try a.read(); XCTAssertEqual(combined.restDays.count,1); XCTAssertEqual(combined.weights.count,1)
        XCTAssertThrowsError(try b.update { $0.preferences.bodyWeight = -1 })
        XCTAssertEqual(try a.read().preferences.bodyWeight,60)
        let encoded = try JSONEncoder().encode(combined)
        let restored = try JSONDecoder().decode(AppData.self,from:encoded)
        try restored.validate(); XCTAssertEqual(restored.restDays,combined.restDays)
    }
    func testActiveEnergyAndPerformedVolume() {
        let sets = [LoggedSet(kg:20,reps:10,rir:2,done:true),LoggedSet(kg:100,reps:10,rir:2,done:false)]
        let log = WorkoutLog(day:"2026-11-16",name:"Push",exercises:[ExerciseLog(id:"bench",name:"Bench",sets:sets)])
        XCTAssertEqual(log.volume,200)
        XCTAssertEqual(log.activeEnergy(weight:60),157.5,accuracy:0.01)
    }
}
