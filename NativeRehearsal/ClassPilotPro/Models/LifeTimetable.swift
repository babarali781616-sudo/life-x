import Foundation
public enum Activity: String, Codable, CaseIterable { case sleep, thm, selfStudy, university, gym, cooking, other }
public struct ScheduleBlock: Equatable, Codable {
    public let start: Int; public let end: Int; public let activity: Activity; public let label: String
    public init(start: Int, end: Int, activity: Activity, label: String) { self.start=start; self.end=end; self.activity=activity; self.label=label }
    public var minutes: Int { end-start }
}
public enum Timetable {
    // Split at civil midnight for allocation only. Sleep completion is a separate waking-date record.
    public static func defaults(weekend: Bool) -> [ScheduleBlock] {
        func b(_ s:Int,_ e:Int,_ a:Activity,_ l:String)->ScheduleBlock { ScheduleBlock(start:s,end:e,activity:a,label:l) }
        let morning = b(0,360,.sleep,"Sleep from previous night")
        let night = b(1320,1440,.sleep,"Sleep until next morning")
        if weekend { return [morning,b(360,405,.other,"Wake / breakfast"),b(405,525,.thm,"TryHackMe 1"),b(525,555,.other,"Break"),b(555,675,.thm,"TryHackMe 2"),b(675,735,.cooking,"Cooking"),b(735,780,.other,"Lunch / prayer"),b(780,870,.thm,"TryHackMe 3"),b(870,915,.other,"Rest / walk"),b(915,1005,.thm,"TryHackMe 4"),b(1005,1035,.other,"Break / snack"),b(1035,1155,.selfStudy,"University self-study"),b(1155,1200,.other,"Dinner / prayer"),b(1200,1290,.other,"Personal time / planning"),b(1290,1320,.other,"Wind-down"),night] }
        return [morning,b(360,380,.other,"Wake / hygiene"),b(380,490,.thm,"TryHackMe 1"),b(490,520,.other,"Breakfast"),b(520,540,.other,"Gym preparation"),b(540,600,.gym,"Gym"),b(600,620,.other,"Return / shower"),b(620,640,.other,"Post-workout meal"),b(640,725,.thm,"TryHackMe 2"),b(725,735,.other,"Prayer / break"),b(735,755,.selfStudy,"University self-study"),b(755,775,.other,"Lunch"),b(775,810,.other,"University travel"),b(810,1170,.university,"University"),b(1170,1200,.other,"Return to hostel"),b(1200,1260,.cooking,"Cooking"),b(1260,1280,.other,"Dinner"),b(1280,1320,.selfStudy,"University self-study"),night]
    }
    public static func validate(_ blocks:[ScheduleBlock]) throws { var cursor=0; for b in blocks.sorted(by:{$0.start<$1.start}) { guard b.start>=0,b.end<=1440,b.end>b.start else {throw ValidationError.invalidInput}; guard b.start>=cursor else {throw ValidationError.overlap}; guard b.start==cursor else {throw ValidationError.incompleteDay}; cursor=b.end }; guard cursor==1440 else {throw ValidationError.incompleteDay} }
    public static func totals(_ blocks:[ScheduleBlock]) throws -> [Activity:Int] { try validate(blocks); return blocks.reduce(into:[:]){$0[$1.activity,default:0]+=$1.minutes} }
    public static func reallocateFreePeriod(_ blocks:[ScheduleBlock], session:ScheduleBlock, confirmedFreePeriod:Range<Int>, actualClasses:[Range<Int>]) throws -> [ScheduleBlock] {
        try validate(blocks); guard session.activity == .thm, session.start < session.end, session.start >= confirmedFreePeriod.lowerBound, session.end <= confirmedFreePeriod.upperBound else {throw ValidationError.invalidInput}; let interval=session.start..<session.end
        guard !actualClasses.contains(where:{$0.overlaps(interval)}) else {throw ValidationError.overlap}; guard let i=blocks.firstIndex(where:{$0.activity == .university && $0.start<=session.start && $0.end>=session.end}) else {throw ValidationError.overlap}; let old=blocks[i]; var split:[ScheduleBlock]=[]; if old.start<session.start {split.append(.init(start:old.start,end:session.start,activity:.university,label:old.label))}; split.append(session); if session.end<old.end {split.append(.init(start:session.end,end:old.end,activity:.university,label:old.label))}; var result=blocks; result.replaceSubrange(i...i,with:split); try validate(result); return result
    }
}
