import Foundation

struct WardrobeNote: Codable, Equatable {
    var id: UUID
    var day, text: String
}
struct WardrobeItemDetails: Codable, Equatable {
    var category = "Tops", subcategory = "", brand = "", pattern = "", fabric = "", composition = "", size = "", fit = ""
    var system = "Unspecified", condition = "", notes = "", purchased = "", place = "", status = "Available", added = "", reminder = ""
    var price, gsm, low, high: Double?
    var favourite = false, colourKnown = true
    var secondary:[String] = [], tags:[String] = [], styles:[String] = [], occasions:[String] = [], seasons:[String] = []
    var measurements:[String:Double] = [:]
    var collections:[UUID] = [], images:[UUID] = []
    var alterations:[WardrobeNote] = [], care:[WardrobeNote] = []
}
struct WardrobeCollection: Codable, Equatable {
    var id:UUID
    var name, icon, hex:String
    var cover:UUID?
}
struct WardrobeSlot: Codable, Equatable { var slot:String; var item:UUID }
struct WardrobeOutfit: Codable, Equatable {
    var id:UUID
    var name, notes:String
    var favourite:Bool
    var pieces:[WardrobeSlot]
}
struct WardrobeWear: Codable, Equatable {
    var id:UUID
    var day, season, title:String
    var outfit:UUID?
    var items:[UUID]
}
struct WardrobeRetired: Codable, Equatable { var id:UUID; var name, hex:String }
struct WardrobeLedger: Codable, Equatable {
    static let names=["Summer 2027","Winter 2026–2027","Winter 2027–2028","Summer 2028","University","Old Money","Quiet Luxury","Minimalist","Smart Casual","Modern Eastern","Formal","Gym","Presentations","Interviews","Eid","Weddings","Everyday essentials"]
    var collections = names.enumerated().map { i,n in
        WardrobeCollection(id:UUID(uuidString:String(format:"DBF50000-0000-4000-8000-%012d",i+1))!,name:n,icon:["Leaf","Fold","Hanger","Sun"][i % 4],hex:["#526A5C","#6C7684","#977E69","#8B9266"][i % 4])
    }
    var outfits:[WardrobeOutfit] = [], wears:[WardrobeWear] = [], retired:[WardrobeRetired] = []
    var remindersOn = false
}
struct WardrobeCommand: Decodable {
    var op:String
    var item:GarmentColourRecord?
    var collection:WardrobeCollection?
    var outfit:WardrobeOutfit?
    var wear:WardrobeWear?
    var id:UUID?
    var ids:[UUID]?
    var status,day,note:String?
    var enabled:Bool?
    var copies:[WardrobePhotoCopy]?
}
enum WardrobeRules {
    static let statuses=["Available","Recently worn","Needs washing","Washing","Drying","Needs ironing","Needs repair","At tailor","Archived"]
    static let slots=["Base layer","Shirt or T-shirt","Trousers","Sweater","Jacket or coat","Footwear","Belt","Watch","Eyewear","Bag","Additional accessories"]
    static func day(_ s:String)->Bool {
        let bytes=Array(s.utf8)
        guard bytes.count==10, bytes[4]==45,bytes[7]==45 else{return false}
        let parts=s.split(separator:"-").compactMap { Int($0) }
        guard parts.count==3,(1900...2200).contains(parts[0]),(1...12).contains(parts[1]) else{return false}
        let y=parts[0],m=parts[1],limit=[31,(y%4==0 && (y%100 != 0 || y%400==0)) ? 29:28,31,30,31,30,31,31,30,31,30,31][m-1]
        return (1...limit).contains(parts[2]) && s == String(format:"%04d-%02d-%02d",y,m,parts[2])
    }
    static func hex(_ s:String)->Bool {
        let b=Array(s.utf8);return b.count==7 && b[0]==35 && b.dropFirst().allSatisfy{(48...57).contains($0)||(65...70).contains($0)}
    }
    static func unique<T:Hashable>(_ a:[T])->Bool {Set(a).count==a.count}
    static func text(_ s:String,_ n:Int=150)->Bool {!s.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && s.count<=n}
    static func validate(_ d:LooksData) throws {
        let items=d.colourNotebook?.wardrobe ?? [],l=d.wardrobeLedger ?? WardrobeLedger()
        let live=Set(items.map(\.id)), retired=Set(l.retired.map(\.id)), known=live.union(retired),cols=Set(l.collections.map(\.id)),looks=Set(l.outfits.map(\.id))
        let issue=StyleProfileIssue("Check wardrobe values, dates, unique IDs and linked records.")
        guard l.collections.count<=512,l.outfits.count<=3000,l.wears.count<=30000,l.retired.count<=30000,
              unique(l.collections.map(\.id)),unique(l.outfits.map(\.id)),unique(l.wears.map(\.id)),unique(l.retired.map(\.id)),live.isDisjoint(with:retired),
              l.retired.allSatisfy({text($0.name)&&hex($0.hex)}),
              l.collections.allSatisfy({text($0.name)&&text($0.icon,32)&&hex($0.hex)&&($0.cover.map(live.contains) ?? true)}),
              l.outfits.allSatisfy({o in text(o.name)&&o.notes.count<=2000 && (1...24).contains(o.pieces.count) && unique(o.pieces.map(\.item)) && unique(o.pieces.filter{$0.slot != "Additional accessories"}.map(\.slot)) && o.pieces.allSatisfy{slots.contains($0.slot)&&known.contains($0.item)}}),
              l.wears.allSatisfy({w in day(w.day)&&text(w.title)&&text(w.season,32) && (w.outfit.map(looks.contains) ?? true) && (1...24).contains(w.items.count) && unique(w.items) && Set(w.items).isSubset(of:known)}) else {throw issue}
        var images=Set<UUID>()
        for g in items {
            guard let x=g.details else{continue}
            let dims=[x.low,x.high].compactMap{$0}
            guard text(x.category,80),[x.subcategory,x.brand,x.pattern,x.fabric,x.composition,x.size,x.fit,x.place,x.condition].allSatisfy({$0.count<=180}),
                  ["Unspecified","Eastern","Western","Fusion"].contains(x.system),x.notes.count<=2000,statuses.contains(x.status),
                  [x.added,x.purchased,x.reminder].allSatisfy({$0.isEmpty || day($0)}),
                  x.price.map({(0...100_000_000).contains($0)}) ?? true,x.gsm.map({(1...5000).contains($0)}) ?? true,
                  dims.allSatisfy({(-50...60).contains($0)}),(x.low ?? -50)<=(x.high ?? 60),
                  x.measurements.count<=32,x.measurements.allSatisfy({text($0.key,60) && $0.value.isFinite && $0.value>0 && $0.value<=1000}),
                  x.secondary.count<=8,x.secondary.allSatisfy(hex),[x.tags,x.styles,x.occasions,x.seasons].allSatisfy({$0.count<=40 && unique($0) && $0.allSatisfy{text($0,100)}}),
                  unique(x.collections),Set(x.collections).isSubset(of:cols),x.images.count<=12,unique(x.images),images.isDisjoint(with:x.images),
                  [x.alterations,x.care].allSatisfy({$0.count<=500 && unique($0.map(\.id)) && $0.allSatisfy{day($0.day)&&text($0.text,500)}}) else{throw issue}
            images.formUnion(x.images)
        }
    }
    static func apply(_ cmd:WardrobeCommand,to d:inout LooksData) throws {
        var n=d.colourNotebook ?? ColourNotebook.initial(),l=d.wardrobeLedger ?? WardrobeLedger()
        let invalid=StyleProfileIssue("The item changed or the selection is invalid. Reopen it and try again.")
        switch cmd.op {
        case "item":
            guard let item=cmd.item,!l.retired.contains(where:{$0.id==item.id}) else{throw invalid}
            if let i=n.wardrobe.firstIndex(where:{$0.id==item.id}) {n.wardrobe[i]=item} else {n.wardrobe.append(item)}
        case "deleteItem":
            guard let i=n.wardrobe.firstIndex(where:{$0.id==cmd.id}) else{throw invalid}
            n.wardrobe.remove(at:i)
        case "collection":
            guard let c=cmd.collection else{throw invalid}
            if let i=l.collections.firstIndex(where:{$0.id==c.id}){l.collections[i]=c}else{l.collections.append(c)}
        case "deleteCollection":
            guard let id=cmd.id else{throw invalid}
            l.collections.removeAll{$0.id==id}
            for i in n.wardrobe.indices{n.wardrobe[i].details?.collections.removeAll{$0==id}}
        case "outfit":
            guard let o=cmd.outfit else{throw invalid}
            if let i=l.outfits.firstIndex(where:{$0.id==o.id}){l.outfits[i]=o}else{l.outfits.append(o)}
        case "deleteOutfit":
            guard let id=cmd.id else{throw invalid}
            l.outfits.removeAll{$0.id==id}
            for i in l.wears.indices where l.wears[i].outfit==id {l.wears[i].outfit=nil}
        case "wear":
            guard let w=cmd.wear,Set(w.items).isSubset(of:Set(n.wardrobe.map(\.id))) else{throw invalid}
            if let old=l.wears.first(where:{$0.id==w.id}){guard old==w else{throw invalid};return}
            if let id=w.outfit {guard let o=l.outfits.first(where:{$0.id==id}),Set(o.pieces.map(\.item))==Set(w.items) else{throw invalid}}
            l.wears.append(w)
        case "deleteWear": l.wears.removeAll{$0.id==cmd.id}
        case "batch":
            guard let ids=cmd.ids,let status=cmd.status,!ids.isEmpty, let date=cmd.day,day(date),Set(ids).isSubset(of:Set(n.wardrobe.map(\.id))) else{throw invalid}
            let selected=Set(ids)
            for i in n.wardrobe.indices where selected.contains(n.wardrobe[i].id){
                var x=n.wardrobe[i].resolvedDetails
                x.status=status
                x.care.append(WardrobeNote(id:UUID(),day:date,text:[status,cmd.note ?? ""].filter{!$0.isEmpty}.joined(separator:" · ")))
                n.wardrobe[i].details=x
            }
        case "reminders": l.remindersOn=cmd.enabled ?? false
        default: throw invalid
        }
        d.colourNotebook=n;d.wardrobeLedger=l
    }
    // This common hook also covers removals made in the Phase 03/04 capsule editor.
    static func reconcile(_ previous:LooksData,_ next:inout LooksData){
        guard var l=next.wardrobeLedger else{return}
        let ids=Set((next.colourNotebook?.wardrobe ?? []).map(\.id))
        let used=Set(l.outfits.flatMap{$0.pieces.map(\.item)}+l.wears.flatMap(\.items))
        let prior=Set(l.retired.map(\.id))
        for g in previous.colourNotebook?.wardrobe ?? [] where !ids.contains(g.id) && used.contains(g.id) && !prior.contains(g.id){
            l.retired.append(WardrobeRetired(id:g.id,name:g.name,hex:g.hex))
        }
        l.retired.removeAll{!used.contains($0.id)}
        for i in l.collections.indices {if let id=l.collections[i].cover,!ids.contains(id){l.collections[i].cover=nil}}
        next.wardrobeLedger=l
    }
    static func mediaIDs(_ d:LooksData)->Set<UUID>{Set((d.colourNotebook?.wardrobe ?? []).flatMap{$0.details?.images ?? []})}
}
extension GarmentColourRecord {
    var resolvedDetails:WardrobeItemDetails {
        if let d=details{return d}
        var d=WardrobeItemDetails()
        d.category=["Top":"Tops","Trousers":"Trousers","Layer":"Winter clothing","Shoes":"Footwear"][role] ?? "Accessories"
        return d
    }
}

struct WardrobePhotoCopy: Codable { let source:UUID; let destination:UUID }

enum WardrobeImageSize:String {case thumbnail, preview, original}
struct WardrobeMedia: Codable {
    let id:UUID
    let thumbnail,preview:Data
    var original:Data?
    var mime:String?
    static func jpeg(_ d:Data,_ cap:Int)->Bool{(4...cap).contains(d.count) && d.starts(with:[255,216]) && d.suffix(2)==Data([255,217])}
    func validate() throws {
        let issue=StyleProfileIssue("Invalid garment image. Use a smaller JPEG, PNG or WebP.")
        guard Self.jpeg(thumbnail,120_000),Self.jpeg(preview,900_000) else{throw issue}
        if let d=original {
            guard d.count<=6*1024*1024 else{throw issue}
            let matches=(mime=="image/jpeg" && Self.jpeg(d,6*1024*1024)) || (mime=="image/png" && d.starts(with:[137,80,78,71,13,10,26,10])) || (mime=="image/webp" && d.starts(with:Data("RIFF".utf8)) && d.dropFirst(8).starts(with:Data("WEBP".utf8)))
            guard matches else{throw issue}
        }else if mime != nil {throw issue}
    }
}
