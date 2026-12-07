import Foundation

public enum ValidationError: Error, Equatable { case invalidInput, overlap, incompleteDay, duplicateCategory }
public enum LifeAttendanceStatus: String, Codable { case attended, missed, excused }
public struct AttendanceResult: Equatable {
    public let percent: Decimal?
    public let safeConsecutiveMisses: Int?
    public let belowTarget: Bool
    public let requiredFutureAttendance: Int?
    public let futureSafeMisses: Int?
    public let unreachable: Bool
}
public enum Attendance {
    // Integer ratio avoids floating-point boundary errors. Counts capped to avoid overflow.
    public static func calculate(attended a: Int, held h: Int, thresholdNumerator n: Int = 75, thresholdDenominator d: Int = 100, planned t: Int? = nil) throws -> AttendanceResult {
        guard a >= 0, h >= a, h <= 1_000_000, n > 0, d >= n, d <= 1_000_000, t.map({ $0 >= h && $0 <= 1_000_000 }) ?? true else { throw ValidationError.invalidInput }
        let below = h > 0 && a*d < h*n
        let needed = t.map { max(0, ($0*n+d-1)/d-a) }
        let impossible = zipOptional(t, needed).map { $0.1 > $0.0-h } ?? false
        return AttendanceResult(percent: h == 0 ? nil : Decimal(a)*100/Decimal(h), safeConsecutiveMisses: h == 0 ? nil : max(0,a*d/n-h), belowTarget: below, requiredFutureAttendance: needed, futureSafeMisses: impossible ? nil : zipOptional(t, needed).map { $0.0-h-$0.1 }, unreachable: impossible)
    }
    public static func calculate(sessions: [LifeAttendanceStatus], excusedCountsAsHeld: Bool, thresholdNumerator: Int = 75, thresholdDenominator: Int = 100, planned: Int? = nil) throws -> AttendanceResult {
        try calculate(attended: sessions.filter { $0 == .attended }.count, held: sessions.filter { $0 != .excused || excusedCountsAsHeld }.count, thresholdNumerator: thresholdNumerator, thresholdDenominator: thresholdDenominator, planned: planned)
    }
}
private func zipOptional<A,B>(_ a: A?, _ b: B?) -> (A,B)? { guard let a = a, let b = b else { return nil }; return (a,b) }

public enum Category: String, CaseIterable, Codable { case thm, discipline, sleep, attendance, selfStudy, gym, food, prayer, creatine
    public var defaultWeight: Int { switch self { case .thm: return 25; case .discipline: return 20; case .sleep: return 15; case .attendance,.selfStudy,.gym: return 10; case .food: return 5; case .prayer: return 3; case .creatine: return 2 } }
}
public enum Measurement: Equatable { case notApplicable, excused, pending, logged(Decimal) }
public struct Contribution { public let category: Category; public let weight: Int; public let measurement: Measurement
    public init(_ category: Category, _ measurement: Measurement, weight: Int? = nil) { self.category = category; self.measurement = measurement; self.weight = weight ?? category.defaultWeight }
}
public enum Rank: String { case elite = "S+", master = "S", expert = "A", advanced = "B", intermediate = "C", beginner = "D", unranked = "F"
    public static func forScore(_ score: Decimal) -> Rank { switch score { case 95...: return .elite; case 90...: return .master; case 80...: return .expert; case 70...: return .advanced; case 60...: return .intermediate; case 50...: return .beginner; default: return .unranked } }
}
public struct Score { public let earned: Decimal; public let applicable: Int; public let logged: Int; public let finalized: Bool
    public var coverage: Decimal? { applicable == 0 ? nil : Decimal(logged)*100/Decimal(applicable) }
    public var percent: Decimal? { guard logged > 0 else { return nil }; let denominator = finalized ? applicable : logged; return denominator > 0 ? earned*100/Decimal(denominator) : nil }
    public var rank: Rank? { percent.map(Rank.forScore) }
}
public enum Scoring {
    public static func fraction(actual: Int, target: Int) throws -> Measurement { guard actual >= 0, target > 0 else { throw ValidationError.invalidInput }; return .logged(min(1,Decimal(actual)/Decimal(target))) }
    public static func calculate(_ rows: [Contribution], finalized: Bool) throws -> Score {
        guard Set(rows.map(\.category)).count == rows.count else { throw ValidationError.duplicateCategory }
        var earned: Decimal = 0; var applicable = 0; var logged = 0
        for row in rows {
            guard (0...100).contains(row.weight) else { throw ValidationError.invalidInput }
            switch row.measurement { case .notApplicable,.excused: continue; case .pending: applicable += row.weight; case .logged(let value):
                guard !value.isNaN, value >= 0 else { throw ValidationError.invalidInput }
                applicable += row.weight; logged += row.weight; earned += Decimal(row.weight)*min(1,value)
            }
        }
        return Score(earned: earned, applicable: applicable, logged: logged, finalized: finalized)
    }
    public static func aggregate(_ days: [Score]) -> Score { let closed = days.filter(\.finalized); return Score(earned: closed.reduce(0){$0+$1.earned}, applicable: closed.reduce(0){$0+$1.applicable}, logged: closed.reduce(0){$0+$1.logged}, finalized: true) }
}

public enum SubscriptionState: Equatable { case scheduled, active, expired }
public struct SubscriptionProgress: Equatable { public let state: SubscriptionState; public let elapsed: Int; public let day: Int?; public let remaining: Int; public let term: Int }
public enum CalendarPolicy {
    public static func calendar(timeZone: TimeZone) -> Calendar { var cal = Calendar(identifier: .gregorian); cal.timeZone = timeZone; return cal }
    public static func subscription(start: Date, end: Date, now: Date, calendar: Calendar) throws -> SubscriptionProgress {
        let s = calendar.startOfDay(for:start), e = calendar.startOfDay(for:end), today = calendar.startOfDay(for:now)
        guard let term = calendar.dateComponents([.day],from:s,to:e).day, term > 0, let delta = calendar.dateComponents([.day],from:s,to:today).day else { throw ValidationError.invalidInput }
        let elapsed = max(0,min(term,delta)); let state: SubscriptionState = delta < 0 ? .scheduled : delta >= term ? .expired : .active
        return SubscriptionProgress(state:state, elapsed:elapsed, day:state == .active ? delta+1 : nil, remaining:term-elapsed,term:term)
    }
    public static func studyDays(_ dates: [Date], through now: Date, calendar: Calendar) -> Int { Set(dates.filter{$0<=now}.map{calendar.startOfDay(for:$0)}).count }
    public static func longestStreak(_ dates: [Date], through now: Date, calendar: Calendar) -> Int {
        let days = Set(dates.filter{$0<=now}.map{calendar.startOfDay(for:$0)}).sorted(); var best = 0; var current = 0; var previous: Date?
        for day in days { current = previous.flatMap{calendar.date(byAdding:.day,value:1,to:$0)} == day ? current+1 : 1; best = max(best,current); previous = day }; return best
    }
}

public struct MealCost { public let source: String; public let minorUnits: Int64; public init(source: String, minorUnits: Int64) throws { guard minorUnits >= 0, !source.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty else { throw ValidationError.invalidInput }; self.source=source; self.minorUnits=minorUnits } }
public enum Money { public static func totals(_ meals:[MealCost]) throws -> (bySource:[String:Int64], total:Int64) { var groups:[String:Int64]=[:]; var total:Int64=0; for meal in meals { let (next, overflow)=total.addingReportingOverflow(meal.minorUnits); guard !overflow else {throw ValidationError.invalidInput}; total=next; groups[meal.source,default:0]+=meal.minorUnits }; return (groups,total) } }
