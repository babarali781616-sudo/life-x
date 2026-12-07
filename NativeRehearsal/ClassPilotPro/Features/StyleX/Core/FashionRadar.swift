import Foundation

struct RadarEvidence: Codable, Equatable {
    var id = UUID()
    var source: String, url: String, published: String, shown: String, verified: String
    var kind: String, summary: String, classification: String, uncertainty: String
    var year: Int, through: Int, season: String
    var referenceHex:String?
}
struct FashionTrend: Codable, Equatable {
    var id = UUID()
    var title: String, category: String, region: String, keyword: String
    var evidence: [RadarEvidence]
}
struct RadarLead: Codable, Equatable {
    var title: String, url: String, published: String
}
struct ResearchHistory: Codable, Equatable {
    var id = UUID()
    var timestamp: String, outcome: String, detail: String
    var newCount = 0, duplicateCount = 0
}
struct MoodboardItem: Codable, Equatable {
    var id: UUID, title: String, note: String, tags: [String], colours: [String]
    var trend: UUID?, garment: UUID?, photo: UUID?
}
struct FashionMoodboard: Codable, Equatable {
    var id: UUID, name: String, items: [MoodboardItem]
}
struct SeasonalWardrobePlan: Codable, Equatable {
    var id: UUID, period: String, name: String, advice: String
    var garments: [UUID], evidence: [UUID]
}
struct RadarPreferences: Codable, Equatable {
    var city = "", cadence = "Manual", notifications = "Off", categories: [String] = []
    var weights = Array(repeating: 1, count: 11), allocation = [70,20,10], blur = 12, opacity = 84
}
struct RadarJournal: Codable, Equatable {
    var preferences = RadarPreferences()
    var bookmarks: [UUID] = [], plans: [SeasonalWardrobePlan] = [], boards: [FashionMoodboard] = []
}
struct FashionRadar: Codable, Equatable {
    var trends: [FashionTrend] = [], inbox: [RadarLead] = [], history: [ResearchHistory] = []
    var journal = RadarJournal()
    var pendingAlerts:[String]?
    var lastSuccess: String?, lastNotification: String?
    static let classifications = ["Established Trend","Emerging Trend","Future Forecast","Timeless Fashion","Declining Trend","Experimental Trend"]
    static let kinds = ["Runway observation","Editorial forecast","Editorial advice","Documented appearance","Adoption evidence","Comparative research","Brand collection"]
    static let categories = ["Clothing shape","Colour","Fabric","Footwear","Grooming","Eastern wear","Accessories"]
    static let seasons = ["All seasons","Spring","Summer","Autumn","Winter","Spring/Summer","Autumn/Winter"]
    static let alerts = ["Relevant menswear","Seasonal collections","Pakistani clothing","Colour discoveries","Saved trend updates","Planning reminders","Garment recommendations"]
    static let templates = ["Summer 2027","Winter 2027–2028","Summer 2028","University wardrobe","Old Money","Quiet Luxury","Modern Eastern","Grooming inspiration","Hairstyle inspiration","Future purchases"]
    static func stable(_ n: Int) -> UUID { UUID(uuidString:String(format:"FA070000-0000-4000-8000-%012d",n))! }
    static func stamp(_ now: Date = Date()) -> String { ISO8601DateFormatter().string(from:now) }
    static func day(_ now: Date = Date()) -> String { String(stamp(now).prefix(10)) }
    static func validDay(_ s:String)->Bool { WardrobeRules.day(s) }
    static func link(_ s: String) -> Bool {
        guard s.count <= 1500, let u = URLComponents(string:s), u.scheme == "https", let host = u.host,
              host.contains("."), !host.hasSuffix(".local"), !host.hasSuffix(".localhost"), !host.contains(":"),
              host.last?.isLetter == true, u.user == nil, u.password == nil, u.port == nil, u.url != nil else {return false}
        return true
    }
    static func canonical(_ url: String) -> String {
        guard var c = URLComponents(string:url) else {return url}
        c.fragment=nil; c.host=c.host?.lowercased()
        c.queryItems=c.queryItems?.filter { !$0.name.lowercased().hasPrefix("utm_") }
        if c.queryItems?.isEmpty == true {c.query=nil}
        if c.path.count>1 && c.path.hasSuffix("/") {c.path.removeLast()}
        return c.string ?? url
    }
    static func initial() -> FashionRadar {
        var r = FashionRadar()
        func entry(_ n:Int, _ title:String, _ category:String, _ region:String, _ keyword:String, _ source:String, _ url:String, _ date:String, _ shown:String, _ year:Int, _ season:String, _ kind:String, _ cls:String, _ summary:String, _ caveat:String) {
            let e=RadarEvidence(id:stable(100+n),source:source,url:url,published:date,shown:shown,verified:"2026-12-06",kind:kind,summary:summary,classification:cls,uncertainty:caveat,year:year,through:year,season:season)
            r.trends.append(FashionTrend(id:stable(n),title:title,category:category,region:region,keyword:keyword,evidence:[e]))
        }
        entry(1,"Slim tailoring on the Milan runway","Clothing shape","International","trousers","Vogue","https://www.vogue.com/article/new-menswear-silhouette-slim-skinny","2026-06-21","2026-06-21",2027,"Spring/Summer","Runway observation","Emerging Trend","Vogue identifies narrow trousers with close-cut jackets at Prada and compares the direction with other menswear collections.","Editorial evidence of repeated runway appearances. Student adoption and Pakistani demand are unknown.")
        entry(2,"Sweater vests in a summer collection","Clothing shape","International","vest","Vogue Runway","https://www.vogue.com/fashion-shows/spring-2027-menswear/prada","2026-06-21","2026-06-21",2027,"Spring/Summer","Runway observation","Established Trend","The Prada review identifies patterned sweater vests in the presented collection.","Established as a collection detail. Summer comfort depends on construction, weight and temperature.")
        entry(3,"Luminous Blue","Colour","International","blue","WGSN × Coloro","https://www.wgsn.com/en/wgsn/press/press-releases/wgsn-and-coloro-reveal-colour-year-2027-luminous-blue-and-s/s-27-key","2025-04-29","",2027,"Spring/Summer","Editorial forecast","Future Forecast","WGSN and Coloro selected Luminous Blue for their 2027 forecast and spring/summer palette.","A commercial colour forecast. An official sRGB HEX and measured adoption are unavailable here.")
        entry(4,"Flared trousers with a kameez","Eastern wear","Pakistan","trousers","Dawn Images","https://images.dawn.com/news/1193462","2025-04-03","",2025,"Spring","Documented appearance","Emerging Trend","Dawn documented flared trousers in several Pakistani celebrities’ Eid looks and described renewed interest.","An Eid sample from 2025. The evidence does not establish everyday use in Punjab.")
        entry(5,"Band collar with a waistcoat","Eastern wear","Pakistan","waistcoat","Dawn Images","https://images.dawn.com/news/1195014","2026-03-18","",2026,"Spring","Editorial advice","Experimental Trend","A Pakistani Eid styling guide proposes pairing a waistcoat with a band-collar shirt and trousers.","A styling proposal for Eid. Shop stock and campus adoption have not been verified.")
        entry(6,"Formal shoes with Eastern dress","Footwear","Pakistan","shoes","Dawn Images","https://images.dawn.com/news/1193462","2025-04-03","",2025,"Spring","Documented appearance","Established Trend","The Eid feature identifies dress shoes worn with kameez and trousers by two performers.","Verified for these appearances only. Local pricing and availability are unknown.")
        entry(7,"Checked tailoring cloth","Fabric","International","check","Vogue Runway","https://www.vogue.com/fashion-shows/spring-2027-menswear/prada","2026-06-21","2026-06-21",2027,"Spring/Summer","Runway observation","Established Trend","The collection review mentions houndstooth and Prince of Wales checks in tailoring fabrics.","The pattern is documented. Fibre, fabric weight and local stock are unconfirmed.")
        entry(8,"Seersucker summer tailoring","Fabric","International","seersucker","Associated Press","https://apnews.com/article/ccd72aac37b3ac069862e3616cf830d0","2026-06-22","",2027,"Spring/Summer","Runway observation","Established Trend","AP reports seersucker in Thom Browne’s Milan spring/summer tailoring.","Collection evidence only. Price, everyday adoption and Pakistani stock are unknown.")
        entry(9,"Layered coats and shirts","Clothing shape","International","coat","Vogue","https://www.vogue.com/article/5-key-takeaways-from-milan-fashion-week-mens-fw26","2026-01-19","2026-01-18",2026,"Autumn/Winter","Runway observation","Established Trend","Vogue’s Milan roundup identifies trench coats and familiar shirts with changed construction at Prada.","Documented for one show. Check the garment weight and local weather before layering.")
        entry(12,"Kurta sets with Peshawari chappals","Eastern wear","Pakistan","kurta","Gul Ahmed Ideas","https://www.gulahmedshop.com/blogs/news/irfan-junejo-gulahmed-ideas","2026-03-12","",2026,"All seasons","Brand collection","Established Trend","The brand’s Irfan Junejo collaboration includes kurtas, shalwar kameez, waistcoats and Peshawari chappals.","An official collection description establishes the assortment. It gives no verified current stock for Gujrat or Gujranwala.")
        entry(13,"A short crew cut","Grooming","International","crew cut","GQ","https://www.gq.com/story/best-short-haircuts-for-men-2026","2026-01-20","",2026,"All seasons","Editorial advice","Timeless Fashion","GQ’s short-hair guide includes the crew cut as a repeatable option that can be adjusted in length.","Editorial guidance and barber perspectives. Personal preference, density and upkeep determine suitability.")
        entry(14,"Neckties in financial offices","Accessories","International","tie","The Guardian","https://www.theguardian.com/fashion/2024/feb/25/get-knotted-ties-get-a-rebrand-as-they-bring-formal-fun-for-men-and-women","2024-02-25","",2024,"All seasons","Comparative research","Declining Trend","The report describes ties losing ground in financial districts while being reinterpreted in fashion settings.","Qualitative reporting from 2024. It does not establish a worldwide decline or a current trend in Pakistan.")
        var vest=r.trends[1].evidence[0]
        vest.id=stable(110);vest.source="Reuters";vest.url="https://www.reuters.com/lifestyle/prada-pares-back-essentials-milan-menswear-show-2026-06-21/"
        vest.summary="Reuters independently records sleeveless V-neck knits with geometric motifs at the same presentation."
        r.trends[1].evidence.append(vest)
        var slim=r.trends[0].evidence[0]
        slim.id=stable(111);slim.source="Associated Press";slim.url="https://apnews.com/article/ccd72aac37b3ac069862e3616cf830d0";slim.published="2026-06-22"
        slim.summary="AP describes slim five-pocket trousers paired with short jackets at Prada.";r.trends[0].evidence.append(slim)
        r.journal.boards = templates.enumerated().map {FashionMoodboard(id:stable(200+$0.offset),name:$0.element,items:[])}
        return r
    }
    var photoIDs: Set<UUID> {Set(journal.boards.flatMap{$0.items.compactMap(\.photo)})}
    static func text(_ s:String,_ max:Int) -> Bool {!s.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && s.count<=max}
    func validate() throws {
        let err=StyleProfileIssue("Review the radar fields, dates, source links and record references.")
        let p=journal.preferences
        guard trends.count<=1500, inbox.count<=250, history.count<=300, journal.plans.count<=500, journal.boards.count<=80,
              p.city.count<=120, ["Manual","Weekly","Every two weeks","Monthly","Seasonal"].contains(p.cadence),
              ["Off","Daily","Weekly","Monthly"].contains(p.notifications), Set(p.categories).isSubset(of:Self.alerts),
              p.weights.count==11,p.weights.allSatisfy({(0...5).contains($0)}), p.weights.contains(where:{$0>0}),
              p.allocation.count==3,p.allocation.allSatisfy({(0...100).contains($0)}),p.allocation.reduce(0,+)==100,
              (0...24).contains(p.blur),(50...100).contains(p.opacity) else {throw err}
        var ids=Set<UUID>(), evidence=Set<UUID>(), titles=Set<String>()
        for t in trends {
            guard ids.insert(t.id).inserted,titles.insert(t.title.lowercased()).inserted,Self.text(t.title,140),Self.categories.contains(t.category),
                  Self.text(t.region,100),Self.text(t.keyword,80),(1...80).contains(t.evidence.count) else {throw err}
            var urls=Set<String>()
            for e in t.evidence {
                guard evidence.insert(e.id).inserted,Self.link(e.url),urls.insert(Self.canonical(e.url)).inserted,Self.text(e.source,100),
                      Self.validDay(e.verified),Self.validDay(e.published), e.published<=e.verified,
                      e.shown.isEmpty || Self.validDay(e.shown), Self.kinds.contains(e.kind),Self.classifications.contains(e.classification),
                      e.classification != "Future Forecast" || e.kind=="Editorial forecast" || e.kind=="Comparative research",
                      e.classification != "Declining Trend" || e.kind=="Comparative research" || e.kind=="Adoption evidence",
                      (1900...2200).contains(e.year),(e.year...2200).contains(e.through),Self.seasons.contains(e.season),
                      (e.referenceHex.map{t.category=="Colour" && WardrobeRules.hex($0)} ?? true),Self.text(e.summary,1500),Self.text(e.uncertainty,1000) else {throw err}
            }
        }
        guard Set(journal.bookmarks).count==journal.bookmarks.count,Set(journal.bookmarks).isSubset(of:ids),
              inbox.allSatisfy({Self.link($0.url) && Self.text($0.title,300) && Self.validDay($0.published)}),
              Set(inbox.map{Self.canonical($0.url)}).count==inbox.count else {throw err}
        var userIDs=Set<UUID>(),photos=Set<UUID>()
        for b in journal.boards {
            guard userIDs.insert(b.id).inserted,Self.text(b.name,100),b.items.count<=100 else {throw err}
            for i in b.items {
                guard userIDs.insert(i.id).inserted,Self.text(i.title,140),i.note.count<=2000,i.tags.count<=20,i.tags.allSatisfy({Self.text($0,80)}),
                      i.colours.count<=16,i.colours.allSatisfy(WardrobeRules.hex),i.trend.map(ids.contains) ?? true,
                      i.photo.map({photos.insert($0).inserted}) ?? true else {throw err}
            }
        }
        for plan in journal.plans {
            guard userIDs.insert(plan.id).inserted,Self.text(plan.name,150),Self.text(plan.period,80),Self.text(plan.advice,2500),
                  plan.garments.count<=24,plan.evidence.count<=32,Set(plan.evidence).isSubset(of:evidence) else {throw err}
        }
    }
    mutating func enqueueAlerts(_ names:[String]) {
        let allowed=journal.preferences.notifications=="Off" ? [] : journal.preferences.categories
        pendingAlerts=Self.alerts.filter{allowed.contains($0) && (names.contains($0) || (pendingAlerts ?? []).contains($0))}
    }
    func digestDue(at now:Date=Date())->Bool {
        guard !(pendingAlerts ?? []).isEmpty,let days=["Daily":1,"Weekly":7,"Monthly":30][journal.preferences.notifications] else{return false}
        guard let time=lastNotification.flatMap({ISO8601DateFormatter().date(from:$0)}) else{return true}
        return now.timeIntervalSince(time)>=Double(days)*86400
    }
    mutating func recheck(_ id:UUID) throws {
        guard let ti=trends.firstIndex(where:{$0.evidence.contains(where:{$0.id==id})}),
              let ei=trends[ti].evidence.firstIndex(where:{$0.id==id}) else {throw StyleProfileIssue("Choose an existing citation.")}
        let old=trends[ti].evidence[ei];trends[ti].evidence[ei].verified=Self.day()
        log("Source rechecked",trends[ti].title+" · "+old.source+" · previous verification "+old.verified)
    }
    mutating func log(_ outcome:String,_ detail:String, count:Int=0, duplicates:Int=0, at:String=stamp()) {
        history.append(ResearchHistory(timestamp:at,outcome:outcome,detail:detail,newCount:count,duplicateCount:duplicates))
        if history.count>300 {history.removeFirst(history.count-300)}
    }
    mutating func review(_ trend:FashionTrend) throws {
        guard trend.evidence.count==1, let e=trend.evidence.first,e.verified<=Self.day() else {throw StyleProfileIssue("Add one dated observation at a time.")}
        if let i=trends.firstIndex(where:{$0.id==trend.id || $0.title.caseInsensitiveCompare(trend.title) == .orderedSame}) {
            if trends[i].evidence.contains(where:{Self.canonical($0.url)==Self.canonical(e.url)}) {throw StyleProfileIssue("This source is already attached to the trend.")}
            let prior=trends[i].evidence.last!.classification
            trends[i].evidence.append(e)
            log("Evidence added",trend.title+" · "+prior+" → "+e.classification)
        } else {trends.append(trend);log("Reviewed trend",trend.title,count:1)}
        inbox.removeAll{Self.canonical($0.url)==Self.canonical(e.url)}
        try validate()
    }
    mutating func merge(_ leads:[RadarLead], publisher:String="Guardian menswear", at:String=stamp()) throws {
        guard !leads.isEmpty else {throw StyleProfileIssue("The feed contained no usable article metadata.")}
        let seen=Set((inbox.map(\.url)+trends.flatMap{$0.evidence.map(\.url)}).map(Self.canonical))
        var urls=seen
        let fresh=leads.filter{urls.insert(Self.canonical($0.url)).inserted}
        inbox=Array((fresh+inbox).prefix(250));lastSuccess=at
        log("Feed verified",publisher+" · metadata for review",count:fresh.count,duplicates:leads.count-fresh.count,at:at)
        try validate()
    }
    func checkNewGarments(_ next:RadarJournal, wardrobe:[GarmentColourRecord]) throws {
        let available=Set(wardrobe.map(\.id)), prior=Dictionary(uniqueKeysWithValues:journal.boards.flatMap{$0.items}.map{($0.id,$0)})
        for item in next.boards.flatMap({$0.items}) {
            if let id=item.garment, prior[item.id]?.garment != id && !available.contains(id) {throw StyleProfileIssue("Choose a garment from the current wardrobe.")}
        }
        let plans=Dictionary(uniqueKeysWithValues:journal.plans.map{($0.id,$0)})
        for plan in next.plans where !Set(plan.garments).subtracting(plans[plan.id]?.garments ?? []).isSubset(of:available) {throw StyleProfileIssue("Refresh the plan’s wardrobe references.")}
    }
}
