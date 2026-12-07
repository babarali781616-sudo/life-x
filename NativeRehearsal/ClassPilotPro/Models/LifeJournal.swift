import Foundation

public struct StudyEntry: Codable, Equatable, Identifiable {
    public var id: UUID
    public var day: String
    public var minutes: Int
    public var room: String
    public var roomCount: Int
    public var notes: String
    public init(id: UUID = UUID(), day: String, minutes: Int, room: String = "", roomCount: Int = 0, notes: String = "") { self.id=id; self.day=day; self.minutes=minutes; self.room=room; self.roomCount=roomCount; self.notes=notes }
}
public struct DailyCheck: Codable, Equatable { public var sleepMinutes: Int?; public var selfStudyMinutes: Int?; public init(sleepMinutes:Int?=nil,selfStudyMinutes:Int?=nil){self.sleepMinutes=sleepMinutes;self.selfStudyMinutes=selfStudyMinutes} }
public struct SubscriptionTerm: Codable, Equatable { public var plan:String; public var start:String; public var end:String; public init(plan:String,start:String,end:String){self.plan=plan;self.start=start;self.end=end} }
public struct LifeJournal: Codable, Equatable {
    public var version = 1
    public var studies: [StudyEntry] = []
    public var checks: [String:DailyCheck] = [:]
    public var overrides: [String:[ScheduleBlock]] = [:]
    public var subscriptions: [SubscriptionTerm] = []
    public init() {}
    public static func date(_ key:String, calendar:Calendar) -> Date? {
        let pieces=key.split(separator:"-",omittingEmptySubsequences:false); guard pieces.count==3, pieces[0].count==4,pieces[1].count==2,pieces[2].count==2,let y=Int(pieces[0]),let m=Int(pieces[1]),let d=Int(pieces[2]),let date=calendar.date(from:DateComponents(year:y,month:m,day:d)),Self.key(date,calendar:calendar)==key else{return nil}; return date
    }
    public static func key(_ date:Date,calendar:Calendar)->String { let p=calendar.dateComponents([.year,.month,.day],from:date); return String(format:"%04d-%02d-%02d",p.year ?? 0,p.month ?? 0,p.day ?? 0) }
    public func validate(calendar:Calendar) throws {
        guard version==1,Set(studies.map(\.id)).count==studies.count else{throw ValidationError.invalidInput}
        var perDay:[String:Int]=[:]
        for entry in studies { guard Self.date(entry.day,calendar:calendar) != nil,(1...1440).contains(entry.minutes),(0...10000).contains(entry.roomCount),entry.room.count<=1000,entry.notes.count<=20000 else{throw ValidationError.invalidInput}; perDay[entry.day,default:0]+=entry.minutes; guard perDay[entry.day,default:0]<=1440 else{throw ValidationError.invalidInput} }
        for (day,check) in checks { guard Self.date(day,calendar:calendar) != nil,[check.sleepMinutes,check.selfStudyMinutes].compactMap({$0}).allSatisfy({(0...1440).contains($0)}) else{throw ValidationError.invalidInput} }
        for (day,blocks) in overrides { guard Self.date(day,calendar:calendar) != nil else{throw ValidationError.invalidInput}; try Timetable.validate(blocks) }
        for term in subscriptions { guard !term.plan.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty,let s=Self.date(term.start,calendar:calendar),let e=Self.date(term.end,calendar:calendar),e>s else{throw ValidationError.invalidInput} }
        let ordered=subscriptions.sorted{$0.start<$1.start}; for (a,b) in zip(ordered,ordered.dropFirst()) { guard a.end<=b.start else{throw ValidationError.overlap} }
    }
    public mutating func put(_ entry:StudyEntry) { if let i=studies.firstIndex(where:{$0.id==entry.id}){studies[i]=entry}else{studies.append(entry)} }
    public func minutes(_ day:String)->Int { studies.filter{$0.day==day}.reduce(0){$0+$1.minutes} }
}
public struct JournalFile {
    public let url:URL; public let calendar:Calendar
    public init(url:URL,calendar:Calendar){self.url=url;self.calendar=calendar}
    public func load() throws -> LifeJournal { guard FileManager.default.fileExists(atPath:url.path) else{return LifeJournal()}; let value=try JSONDecoder().decode(LifeJournal.self,from:Data(contentsOf:url)); try value.validate(calendar:calendar);return value }
    public func save(_ value:LifeJournal)throws { try value.validate(calendar:calendar);let e=JSONEncoder();e.outputFormatting=[.sortedKeys];try e.encode(value).write(to:url,options:.atomic) }
}
