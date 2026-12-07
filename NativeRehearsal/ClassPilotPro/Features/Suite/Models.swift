import Foundation

struct RoutineTask: Codable, Identifiable, Equatable {
    var id: String
    var title: String
    var start: Int
    var minutes: Int
    var detail: String
    var weekend: Bool
    var category: String
    var optional: Bool = false
    var meal: String? = nil
}
struct Food: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var basis: String
    func nutrients(_ grams: Double) -> Nutrition {
        Nutrition(kcal: kcal * grams / 100, protein: protein * grams / 100, carbs: carbs * grams / 100, fat: fat * grams / 100)
    }
}
struct Nutrition {
    var kcal = 0.0, protein = 0.0, carbs = 0.0, fat = 0.0
    static func + (a: Self, b: Self) -> Self {
        Self(kcal: a.kcal+b.kcal, protein: a.protein+b.protein, carbs: a.carbs+b.carbs, fat: a.fat+b.fat)
    }
}
struct FoodLog: Codable, Identifiable {
    var id = UUID().uuidString
    var day: String
    var meal: String
    var food: Food // Snapshot: editing a food must not rewrite history.
    var grams: Double
}
struct Exercise: Codable, Identifiable {
    var id: String
    var name: String
    var sets: Int
    var low: Int
    var high: Int
    var note: String
}
struct LoggedSet: Codable, Identifiable {
    var id = UUID().uuidString
    var kg = 0.0
    var reps = 0
    var rir = 2
    var done = false
}
struct ExerciseLog: Codable, Identifiable {
    var id: String
    var name: String
    var sets: [LoggedSet]
}
struct WorkoutLog: Codable, Identifiable {
    var id: String { day }
    var day: String
    var name: String
    var exercises: [ExerciseLog]
    var minutes = 60.0
    var effortMET = 3.5
    var complete = false
    var notes = ""
    var volume: Double { exercises.flatMap(\.sets).filter(\.done).reduce(0) { $0 + $1.kg * Double($1.reps) } }
    func activeEnergy(weight: Double) -> Double { max(0, effortMET - 1) * 3.5 * weight / 200 * minutes }
}
struct WeightLog: Codable, Identifiable {
    var id: String { day }
    var day: String
    var kg: Double
}
struct FocusLog: Codable, Identifiable {
    var id = UUID().uuidString
    var day: String
    var minutes: Int
}
struct SuitePreferences: Codable {
    var trainingCalories = 2840.0
    var restCalories = 2350.0
    var protein = 120.0
    var bodyWeight = 60.0
    var theme = "System"
}
struct AppData: Codable {
    var version = 1
    var tasks = Seed.tasks
    var foods = Seed.foods
    var checks: [String: [String]] = [:]
    var foodLogs: [FoodLog] = []
    var workouts: [WorkoutLog] = []
    var weights: [WeightLog] = []
    var focus: [FocusLog] = []
    var restDays: [String] = []
    var preferences = SuitePreferences()
    func totals(_ day: String) -> Nutrition { foodLogs.filter { $0.day == day }.reduce(Nutrition()) { $0 + $1.food.nutrients($1.grams) } }
    func isDone(_ task: RoutineTask, day: String) -> Bool {
        if let meal = task.meal, foodLogs.contains(where: { $0.day == day && $0.meal == meal }) { return true }
        return checks[day, default: []].contains(task.id)
    }
    var xp: Int {
        let taskIDs = Set(tasks.filter { !$0.optional }.map(\.id))
        let routine = checks.values.reduce(0) { $0 + min(20, Set($1).intersection(taskIDs).count) * 5 }
        return routine + Set(workouts.filter(\.complete).map(\.day)).count * 50 + Set(restDays).count * 30 + Set(foodLogs.map(\.day)).count * 10
    }
    func validate() throws {
        func validNutrients(_ food: Food) -> Bool {
            !food.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            [food.kcal,food.protein,food.carbs,food.fat].allSatisfy { $0.isFinite && (0...1000).contains($0) }
        }
        guard version == 1, tasks.count <= 500, foods.count <= 10000,
              Set(tasks.map(\.id)).count == tasks.count,
              Set(foods.map(\.id)).count == foods.count else { throw DataError.invalid }
        guard (20...400).contains(preferences.bodyWeight),
              (800...10000).contains(preferences.trainingCalories),
              (800...10000).contains(preferences.restCalories),
              (20...400).contains(preferences.protein) else { throw DataError.invalid }
        guard tasks.allSatisfy({ (0..<1440).contains($0.start) && (1...1440).contains($0.minutes) && !$0.title.isEmpty }),
              foods.allSatisfy(validNutrients),
              foodLogs.allSatisfy({ (0.1...10000).contains($0.grams) && SuiteDay.valid($0.day) && validNutrients($0.food) }),
              weights.allSatisfy({ SuiteDay.valid($0.day) && (20...400).contains($0.kg) }),
              checks.keys.allSatisfy(SuiteDay.valid),
              restDays.allSatisfy({ SuiteDay.valid($0) && SuiteDay.weekend(SuiteDay.date($0)) }),
              focus.allSatisfy({ SuiteDay.valid($0.day) && (1...180).contains($0.minutes) }) else { throw DataError.invalid }
        guard Set(workouts.map(\.day)).count == workouts.count else { throw DataError.invalid }
        for workout in workouts {
            guard SuiteDay.valid(workout.day), (1...300).contains(workout.minutes),
                  (1...12).contains(workout.effortMET) else { throw DataError.invalid }
            let sets = workout.exercises.flatMap(\.sets)
            guard sets.allSatisfy({ (0...1000).contains($0.kg) && (0...200).contains($0.reps) &&
                (0...10).contains($0.rir) && (!$0.done || $0.reps > 0) }) else { throw DataError.invalid }
            if workout.complete && !sets.contains(where: { $0.done && $0.reps > 0 }) { throw DataError.invalid }
        }
    }

}
enum DataError: LocalizedError { case invalid
    var errorDescription: String? { "Invalid data. Check numbers, dates and file version. No changes were saved." }
}
enum SuiteDay {
    static func key(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year,.month,.day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }
    static func date(_ key: String) -> Date {
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return .distantPast }
        return Calendar.current.date(from: DateComponents(year:p[0],month:p[1],day:p[2])) ?? .distantPast
    }
    static func valid(_ key: String) -> Bool { key.count == 10 && self.key(date(key)) == key }
    static func weekend(_ date: Date) -> Bool { [1,7].contains(Calendar.current.component(.weekday, from: date)) }
    static func minute(_ date: Date) -> Int { Calendar.current.component(.hour, from:date)*60 + Calendar.current.component(.minute, from:date) }
    static func time(_ minute: Int) -> String { String(format:"%02d:%02d", (minute/60)%24, minute%60) }
    static func rank(_ xp: Int) -> String {
        if xp >= 10000 { return "Diamond" }; if xp >= 5000 { return "Platinum" }; if xp >= 2000 { return "Gold" }; if xp >= 500 { return "Silver" }; return "Bronze"
    }
    static func nextRank(_ xp: Int) -> Int { [500,2000,5000,10000].first(where: { $0 > xp }) ?? 10000 }
}
