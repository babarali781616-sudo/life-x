import Foundation

struct StylistPiece: Codable, Equatable {
    var item: UUID
    var slot,name,hex,previewHex: String
    var width,length: Int
}
struct StylistFactor: Codable, Equatable {
    var key,reason: String
    var value,weight: Int
}
struct StylistPurchase: Codable, Equatable {
    var name,category,colour,fabric,fit,priority,reason,source: String
    var companions:[UUID]
    var combinations:Int
    var minPKR,maxPKR:Double?
}
struct StylistCard: Codable, Equatable {
    var id:UUID
    var type,summary,season,occasion,style,fit,fabric: String
    var pieces:[StylistPiece]
    var purchases:[StylistPurchase]
    var palette,grooming,uncertainty:[String]
    var factors:[StylistFactor]
    var alternatives:[UUID]
}
struct StylistTurn: Codable, Equatable {
    var id:UUID
    var question,answer,language:String
    var cards:[UUID]
}
struct StylistChat: Codable, Equatable {var id:UUID;var name:String;var turns:[StylistTurn]}
struct StylistFeedback: Codable, Equatable {var id,card:UUID;var kind,detail:String}
struct StylistDay: Codable, Equatable {var id:UUID;var date,title,note:String;var card:UUID?}
struct StylistPlan: Codable, Equatable {var id:UUID;var name,kind:String;var days:[StylistDay]}
struct StylistPreferences: Codable, Equatable {
    var weights=Dictionary(uniqueKeysWithValues:StylistBook.keys.map{($0,3)})
    var learning=true, additions=false, grooming=true
    var style="",comfort="Balanced"
}
struct StylistStudy: Codable, Equatable {var photo:UUID;var attributes:[String:String]}
struct StylistBook: Codable, Equatable {
    static let keys=["Colour","Weather","Fit","Occasion","Style","Availability","Comfort","Budget"]
    static let types=["Outfit","Fit","Colour","Grooming","Shopping","Alterations","Layering","Analysis"]
    static let feedbackTypes=["Like","Dislike","Save as favourite","Not my style","Too expensive","Uncomfortable","Wrong fit","Wrong colour","Already own something similar","Prefer a different fabric","Prefer Eastern clothing"]
    static let planTypes=["Seven-day university","Thirty-day rotation","Summer wardrobe","Winter wardrobe","Special occasion","Presentation","Budget upgrade","Weekly grooming"]
    static let attributes=["Category","Primary colour","Secondary colours","Pattern","Visible proportions","Possible fit","Layering","Colour coordination","Occasion","Style"]
    var cards:[StylistCard]=[], chats:[StylistChat]=[], saved:[UUID]=[], feedback:[StylistFeedback]=[], plans:[StylistPlan]=[]
    var preferences=StylistPreferences()
    var study:StylistStudy?
    func validate() throws {
        let error=StyleProfileIssue("Invalid stylist record. Review the selection, dates, weights or storage limits.")
        func text(_ s:String,_ n:Int=900)->Bool{!s.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && s.count<=n}
        func unique<T:Hashable>(_ a:[T])->Bool{a.count==Set(a).count}
        let ids=Set(cards.map(\.id)),k=Set(Self.keys),p=preferences
        func refs(_ a:[UUID],_ limit:Int)->Bool {a.count<=limit && unique(a) && Set(a).isSubset(of:ids)}
        guard cards.count<=1200,unique(cards.map(\.id)),refs(saved,1200),chats.count<=100,unique(chats.map(\.id)),
              plans.count<=150,unique(plans.map(\.id)),feedback.count<=2400,unique(feedback.map(\.id)),
              Set(p.weights.keys)==k,p.weights.values.allSatisfy({(0...5).contains($0)}),p.weights.values.contains(where:{$0>0}),
              p.style.count<=100,["Balanced","Runs hot","Runs cold","Room to move"].contains(p.comfort) else{throw error}
        for c in cards{
            guard Self.types.contains(c.type),[c.summary,c.season,c.occasion,c.style,c.fit,c.fabric].allSatisfy({text($0)}),
                  c.pieces.count<=24,unique(c.pieces.map(\.item)),c.pieces.allSatisfy({WardrobeRules.slots.contains($0.slot)&&text($0.name,150)&&WardrobeRules.hex($0.hex)&&WardrobeRules.hex($0.previewHex)&&(75...125).contains($0.width)&&(75...125).contains($0.length)}),
                  c.palette.count<=24,c.palette.allSatisfy(WardrobeRules.hex),c.purchases.count<=12,c.factors.count==8,Set(c.factors.map(\.key))==k,
                  c.factors.allSatisfy({(0...100).contains($0.value)&&(0...5).contains($0.weight)&&text($0.reason)}),c.factors.contains(where:{$0.weight>0}),
                  [c.grooming,c.uncertainty].allSatisfy({$0.count<=24 && $0.allSatisfy{text($0)}}),refs(c.alternatives,8),!c.alternatives.contains(c.id) else{throw error}
            for s in c.purchases{
                let prices=[s.minPKR,s.maxPKR].compactMap{$0}
                guard [s.name,s.category,s.colour,s.fabric,s.fit,s.reason,s.source].allSatisfy({text($0)}),["Essential","Useful","Optional","Luxury"].contains(s.priority),
                      (0...30).contains(s.combinations),s.companions.count<=90,unique(s.companions),prices.count != 1,prices.allSatisfy({$0.isFinite&&(0...1e8).contains($0)}),(s.minPKR ?? 0)<=(s.maxPKR ?? 0) else{throw error}
            }
        }
        for chat in chats{
            guard text(chat.name,150),chat.turns.count<=200,unique(chat.turns.map(\.id)),chat.turns.allSatisfy({text($0.question,1500)&&text($0.answer,3500)&&["English","Urdu","Roman Urdu"].contains($0.language)&&refs($0.cards,8)}) else{throw error}
        }
        guard feedback.allSatisfy({ids.contains($0.card)&&Self.feedbackTypes.contains($0.kind)&&$0.detail.count<=120}) else{throw error}
        for plan in plans {
            guard text(plan.name,150),Self.planTypes.contains(plan.kind),(1...31).contains(plan.days.count),unique(plan.days.map(\.id)),plan.days.allSatisfy({WardrobeRules.day($0.date)&&text($0.title,180)&&$0.note.count<=1400&&($0.card.map(ids.contains) ?? true)}) else{throw error}
        }
        if let a=study {guard Set(a.attributes.keys)==Set(Self.attributes),a.attributes.values.allSatisfy({$0.count<=180}) else{throw error}}
    }
    func validateNewReferences(replacing old:StylistBook?,wardrobe:[GarmentColourRecord]) throws {
        try validate()
        let by=Dictionary(uniqueKeysWithValues:wardrobe.map{($0.id,$0)}),prior=Dictionary(uniqueKeysWithValues:(old?.cards ?? []).map{($0.id,$0)})
        for c in cards where prior[c.id] != c {
            guard prior[c.id]==nil,c.pieces.allSatisfy({p in by[p.item]?.name==p.name && by[p.item]?.hex.uppercased()==p.hex && ["Available","Recently worn"].contains(by[p.item]?.resolvedDetails.status ?? "")}),
                  c.purchases.allSatisfy({$0.companions.allSatisfy{by[$0] != nil}}) else {throw StyleProfileIssue("A referenced garment changed or became unavailable. Generate again.")}
        }
    }
}

extension LooksData {
    mutating func addStylistWeekly(_ title:String)throws{
        let name=title.trimmingCharacters(in:.whitespacesAndNewlines)
        guard WardrobeRules.text(name,140) else{throw StyleProfileIssue("Enter a weekly routine title.")}
        if !tasks.contains(where:{$0.title.caseInsensitiveCompare(name) == .orderedSame && $0.period == .weekly}) {tasks.append(LooksTask(name,.weekly))}
    }
}
