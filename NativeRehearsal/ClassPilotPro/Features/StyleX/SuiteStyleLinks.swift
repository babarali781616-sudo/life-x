import Foundation

// Shares existing Suite task IDs and completion storage. LOOKS X owns only the reference.
extension AppData {
    func looksTask(id: String, day: String) -> RoutineTask? {
        tasks.first { $0.id == id && $0.meal == nil && $0.weekend == SuiteDay.weekend(SuiteDay.date(day)) }
    }
    mutating func setLooksCompletion(id: String, day: String, done: Bool) throws {
        guard SuiteDay.valid(day), looksTask(id:id,day:day) != nil else {
            throw StyleProfileIssue("The linked task is unavailable on this date. Review the original Discipline schedule.")
        }
        var ids = checks[day,default:[]].filter { $0 != id }
        if done { ids.append(id) }
        checks[day] = ids
    }
    var latestLooksWorkout: WorkoutLog? { workouts.filter(\.complete).max { $0.day < $1.day } }
    var latestLooksWeight: WeightLog? { weights.max { $0.day < $1.day } }
}
