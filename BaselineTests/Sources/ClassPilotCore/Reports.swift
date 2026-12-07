import Foundation

struct AttendanceReport {
    let attended: Int
    let missed: Int
    let target: Int
    let planned: Int?
    init(_ course: Course) {
        attended = course.sessions.filter { $0.status == .present }.count
        missed = course.sessions.count - attended
        target = course.targetBP
        planned = course.planned
    }
    var held: Int { attended + missed }
    var percent: Double? { held == 0 ? nil : 100 * Double(attended) / Double(held) }
    var percentText: String { percent.map { String(format: "%.1f%%", $0) } ?? "--" }
    var below: Bool { held > 0 && attended * 10000 < target * held }
    var near: Bool { held > 0 && !below && attended * 10000 <= (target + 500) * held }
    var safe: Int { target > 0 ? max(0, attended * 10000 / target - held) : 0 }
    private func ceilDiv(_ n: Int, _ d: Int) -> Int { n <= 0 ? 0 : (n + d - 1) / d }
    var recover: Int? {
        if target == 10000 { return missed > 0 ? nil : 0 }
        return ceilDiv(target * held - attended * 10000, 10000 - target)
    }
    var remaining: Int? { planned.flatMap { $0 >= held ? $0 - held : nil } }
    var required: Int? {
        guard let total = planned, remaining != nil else { return nil }
        return ceilDiv(total * target - attended * 10000, 10000)
    }
    var semesterMisses: Int? {
        guard let r = remaining, let n = required, n <= r else { return nil }
        return r - n
    }
    var status: String { held == 0 ? "No sessions" : below ? "Below target" : near ? "Near target" : "Healthy" }
    var instruction: String {
        if let needed = required, let left = remaining, needed > left { return "Semester target is mathematically impossible. Review the plan with your instructor." }
        if recover == nil { return "Cannot recover to 100% with additional classes." }
        if let n = recover, n > 0 { return "Attend the next \(n) consecutive session\(n == 1 ? "" : "s") to reach your target." }
        if held == 0 { return "Log your first class session." }
        if target == 0 { return "There is no minimum attendance requirement." }
        return safe == 0 ? "Attend your next session to stay on target." : "You can miss \(safe) consecutive session\(safe == 1 ? "" : "s") at your current target."
    }
}
struct FoodReport {
    let records: [Meal]
    var eaten: Int { records.filter { $0.status == .ate }.count }
    var skipped: Int { records.count - eaten }
    func count(_ s: MealSource) -> Int { records.filter { $0.status == .ate && $0.source == s }.count }
    func spend(_ s: MealSource) -> Int { records.filter { $0.status == .ate && $0.source == s }.reduce(0) { $0 + $1.paisa } }
    var total: Int { records.reduce(0) { $0 + $1.paisa } }
    var average: Int? { eaten == 0 ? nil : total / eaten + ((total % eaten) * 2 >= eaten ? 1 : 0) }
}
struct PersonReport {
    let totals: [String: Int]
    let skipped: Set<String>
    init(_ data: DataSet, _ person: PersonID) {
        var doses: [String: Int] = [:]
        for entry in data.intakes where entry.personID == person { doses[entry.date, default: 0] += entry.amountMg }
        totals = doses
        skipped = Set(data.skips.filter { $0.personID == person }.map(\.date))
    }
    func state(_ day: String) -> DayState { totals[day] != nil ? .taken : skipped.contains(day) ? .skipped : .blank }
    func streak(asOf day: String) -> Int {
        var cursor = state(day) == .blank ? Day.offset(day, -1) : day
        var count = 0
        while totals[cursor] != nil {
            count += 1
            let prior = Day.offset(cursor, -1)
            guard prior < cursor else { break }
            cursor = prior
        }
        return count
    }
    func summary(_ range: ClosedRange<String>) -> (mg: Int, taken: Int, skips: Int, blanks: Int, average: Int?) {
        let taken = totals.filter { range.contains($0.key) }
        let skipCount = skipped.filter { range.contains($0) }.count
        let sum = taken.values.reduce(0,+)
        let n = taken.count
        let avg = n == 0 ? nil : sum / n + ((sum % n) * 2 >= n ? 1 : 0)
        return (sum, n, skipCount, max(0, Day.count(range.lowerBound, range.upperBound) - n - skipCount), avg)
    }
}
