import AppKit
import CoreText
import UserNotifications

@MainActor enum LifestyleServices {
    static func pdf(_ text:String)throws->Data {
        guard !text.isEmpty,text.utf8.count<=1_500_000 else{throw StyleProfileIssue("Choose a smaller report.")}
        let out=NSMutableData(),page=CGRect(x:0,y:0,width:595,height:842)
        var box=page
        guard let consumer=CGDataConsumer(data:out as CFMutableData),let ctx=CGContext(consumer:consumer,mediaBox:&box,nil) else{throw StyleProfileIssue("PDF unavailable.")}
        let body=NSAttributedString(string:text,attributes:[.font:NSFont.systemFont(ofSize:11),.foregroundColor:NSColor.black])
        let setter=CTFramesetterCreateWithAttributedString(body as CFAttributedString),path=CGPath(rect:page.insetBy(dx:36,dy:42),transform:nil)
        var start=0
        while start<body.length {
            ctx.beginPDFPage(nil);let frame=CTFramesetterCreateFrame(setter,CFRange(location:start,length:0),path,nil)
            CTFrameDraw(frame,ctx);ctx.endPDFPage()
            let n=CTFrameGetVisibleStringRange(frame).length
            guard n>0 else{throw StyleProfileIssue("Report could not be laid out.")}
            start+=n
        }
        ctx.closePDF();return out as Data
    }
    struct Reminder:Decodable {var key:String, category:String, title:String, day:String, hour:Int, minute:Int}
    private static var generation=0
    static func reminders(_ list:[Reminder],settings:LifestyleSettings)async throws {
        guard list.count<=32 else{throw StyleProfileIssue("Too many reminders in this digest.")}
        generation+=1;let version=generation,center=UNUserNotificationCenter.current(),cal=Calendar.current
        let old=await center.pendingNotificationRequests()
        guard version==generation else{return}
        center.removePendingNotificationRequests(withIdentifiers:old.map(\.identifier).filter{$0.hasPrefix("stylex.life8.")})
        guard settings.frequency != "Off" else{return}
        for n in list {
            guard version==generation else{return}
            guard settings.alerts.contains(n.category),WardrobeRules.day(n.day),WardrobeRules.text(n.title,240),WardrobeRules.text(n.key,100),(0...23).contains(n.hour),(0...59).contains(n.minute) else{continue}
            let bits=n.day.split(separator:"-").compactMap{Int($0)}
            var c=DateComponents();c.year=bits[0];c.month=bits[1];c.day=bits[2];c.hour=n.hour;c.minute=n.minute
            guard let date=cal.date(from:c),date>Date() else{continue}
            let content=UNMutableNotificationContent();content.title="STYLE X · Daily planner";content.body=n.title
            try await center.add(UNNotificationRequest(identifier:"stylex.life8."+n.key,content:content,trigger:UNCalendarNotificationTrigger(dateMatching:c,repeats:false)))
        }
    }
}
