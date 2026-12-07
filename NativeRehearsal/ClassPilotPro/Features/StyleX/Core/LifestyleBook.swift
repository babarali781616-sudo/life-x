import Foundation

/// All monetary fields use integer paisa. An absent value means unrecorded.
struct FashionBudget:Codable,Equatable {
    var month:String
    var limits:[String:Int]
    var rollover:Bool
}
struct ShopList:Codable,Equatable {var id:UUID, name:String}
struct ShoppingItem:Codable,Equatable {
    var id:UUID, name:String, category:String, subtype:String, role:String, hex:String, fabric:String, fit:String, season:String, occasion:String
    var priority:String, status:String, notes:String, due:String, url:String
    var target:Int?, list:UUID?, photo:UUID?, reason:String?, quantity:Int?, checks:[String]?
}
struct PriceObservation:Codable,Equatable {
    var id:UUID, day:String, price:Int, sale:Int?, shipping:Int?, stock:String, sizes:String
    var origin:String?
}
struct ProductListing:Codable,Equatable {
    var id:UUID, item:UUID, retailer:String, title:String, url:String, policy:String, specs:String, comparable:Bool
    var history:[PriceObservation]
}
struct FashionExpense:Codable,Equatable {
    var id:UUID, item:UUID?, garment:UUID?, product:UUID?, name:String, category:String, season:String, day:String, total:Int, notes:String
}
struct CalendarPiece:Codable,Equatable {var item:UUID, name:String, slot:String}
struct OutfitEntry:Codable,Equatable {
    var id:UUID, day:String, time:String, activity:String, title:String, notes:String, grooming:String, weather:String
    var source:String?, saved:UUID?, rotation:UUID?, pieces:[CalendarPiece]
}
struct RotationPlan:Codable,Equatable {var id:UUID, name:String, start:String, end:String}
struct OccasionPlan:Codable,Equatable {var id:UUID, title:String, day:String, entry:UUID?, steps:[String], done:[String], budget:Int?, shopping:String}
struct GroomingProduct:Codable,Equatable {
    var id:UUID, name:String, kind:String, purchased:String, expiry:String, replace:String, quantity:String, sensitivities:String, notes:String
    var price:Int?, supply:UUID?, archived:Bool
}
struct CareTask:Codable,Equatable {
    var id:UUID, title:String, kind:String, day:String, time:String, interval:Int, rest:[Int], done:Bool, garment:UUID?, routine:UUID?
}
struct LifestyleSettings:Codable,Equatable {
    var itemRepeat=1, outfitRepeat=2, laundryDays=7, opacity=86
    var alerts:[String]=[], frequency="Off", quietFrom=22, quietUntil=8
}
struct PurchaseInput:Decodable {
    var id:UUID, item:UUID?, name:String, category:String, season:String, day:String, total:Int, notes:String
}
struct LifestyleBook:Codable,Equatable {
    var budgets:[FashionBudget]=[], lists:[ShopList]=[], items:[ShoppingItem]=[], listings:[ProductListing]=[]
    var expenses:[FashionExpense]=[], entries:[OutfitEntry]=[], rotations:[RotationPlan]=[], occasions:[OccasionPlan]=[]
    var products:[GroomingProduct]=[], maintenance:[CareTask]=[], dismissed:[String]=[]
    var settings=LifestyleSettings()
    static let cats=["Clothing","Grooming","Footwear","Accessories","Tailoring","Maintenance"]
    static let limits=["Monthly","Annual","Summer","Winter"]+cats
    static let priorities=["Essential","High priority","Useful","Optional","Luxury","Not recommended at present"]
    static let statuses=["Wishlist","Planned","Delayed","Purchased","Archived","Reused"]
    static let alerts=["Tomorrow’s outfit","University presentation","Laundry","Alterations","Essential purchases","Budget limits","Product replacement","Price drops","Seasonal preparation","Grooming"]
    static func money(_ n:Int?)->Bool {n.map{(0...100_000_000_000).contains($0)} ?? true}
    static func day(_ s:String)->Bool {s.isEmpty || WardrobeRules.day(s)}
    static func time(_ s:String)->Bool {
        if s.isEmpty{return true};let a=s.split(separator:":").compactMap{Int($0)}
        return a.count==2 && (0...23).contains(a[0]) && (0...59).contains(a[1]) && s==String(format:"%02d:%02d",a[0],a[1])
    }
    static func link(_ s:String)->Bool {s.isEmpty || FashionRadar.link(s)}
    var photos:Set<UUID>{Set(items.compactMap(\.photo))}
    static func initial(_ d:LooksData)->Self {
        var b=Self()
        // Import only paid, dated garments. Older budget guesses and planned supplies do not become expenses.
        for g in d.colourNotebook?.wardrobe ?? [] {
            let det=g.resolvedDetails
            if let price=det.price,price.isFinite,price>=0,price<=1_000_000_000,WardrobeRules.day(det.purchased) {
                b.expenses.append(FashionExpense(id:g.id,item:nil,garment:g.id,product:nil,name:g.name,category:g.role=="Shoes" ? "Footwear":ColourNotebook.roles.prefix(3).contains(g.role) ? "Clothing":"Accessories",season:det.seasons.first ?? "",day:det.purchased,total:Int((price*100).rounded()),notes:"Imported dated wardrobe purchase"))
            }
        }
        return b
    }
    // A purchase entered directly in Digital Wardrobe also belongs to the local spending ledger.
    // Dated history survives garment removal, archiving and a later blank purchase field.
    static func reconcileWardrobe(_ old: LooksData, _ next: inout LooksData) {
        guard var book = next.lifestylePlanner,
              old.colourNotebook?.wardrobe != next.colourNotebook?.wardrobe else { return }
        let previous = Dictionary(uniqueKeysWithValues: (old.colourNotebook?.wardrobe ?? []).map { ($0.id, $0.resolvedDetails) })
        let byGarment = Dictionary(uniqueKeysWithValues: book.expenses.enumerated().compactMap { at, expense in expense.garment.map { ($0, at) } })
        for g in next.colourNotebook?.wardrobe ?? [] {
            let detail = g.resolvedDetails
            guard let price = detail.price, price.isFinite, price >= 0, price <= 1_000_000_000,
                  WardrobeRules.day(detail.purchased),
                  previous[g.id]?.price != price || previous[g.id]?.purchased != detail.purchased else { continue }
            let total = Int((price * 100).rounded())
            if let at = byGarment[g.id] {
                book.expenses[at].total = total
                book.expenses[at].day = detail.purchased
            } else {
                let category = g.role == "Shoes" ? "Footwear" : ColourNotebook.roles.prefix(3).contains(g.role) ? "Clothing" : "Accessories"
                book.expenses.append(FashionExpense(id: UUID(), item: nil, garment: g.id, product: nil, name: g.name, category: category, season: detail.seasons.first ?? "", day: detail.purchased, total: total, notes: "Dated wardrobe purchase"))
            }
        }
        next.lifestylePlanner = book
    }
    func validate() throws {
        let err=StyleProfileIssue("Check the amounts, dates, names and linked records in the lifestyle planner.")
        let label=WardrobeRules.text, unique=WardrobeRules.unique as ([UUID])->Bool
        let ids=Set(items.map(\.id)),listIDs=Set(lists.map(\.id)),rotationIDs=Set(rotations.map(\.id)),eventIDs=Set(entries.map(\.id))
        guard items.count<=2500,listings.count<=3000,expenses.count<=15000,entries.count<=10000,maintenance.count<=2000,
              products.count<=2500,lists.count<=250,occasions.count<=1000,rotations.count<=1000,budgets.count<=1200,
              [items.map(\.id),lists.map(\.id),listings.map(\.id),expenses.map(\.id),entries.map(\.id),rotations.map(\.id),occasions.map(\.id),products.map(\.id),maintenance.map(\.id)].allSatisfy(unique),
              unique(items.compactMap(\.photo)),unique(expenses.compactMap(\.item)),unique(expenses.compactMap(\.garment)),unique(expenses.compactMap(\.product)),
              Set(budgets.map(\.month)).count==budgets.count,lists.allSatisfy({label($0.name,100)}),
              budgets.allSatisfy({WardrobeRules.day($0.month+"-01") && Set($0.limits.keys).isSubset(of:Self.limits) && $0.limits.values.allSatisfy{Self.money($0)}}),
              dismissed.count<=500,dismissed.allSatisfy({label($0,140)}) else{throw err}
        for i in items {
            guard label(i.name,150),Self.cats.contains(i.category),i.subtype.count<=100,ColourNotebook.roles.contains(i.role),WardrobeRules.hex(i.hex),
                  [i.fabric,i.fit,i.season,i.occasion].allSatisfy({$0.count<=120}),Self.priorities.contains(i.priority),Self.statuses.contains(i.status),Self.money(i.target),
                  Self.day(i.due),Self.link(i.url),i.notes.count<=2000,(i.reason ?? "").count<=1000,i.list.map(listIDs.contains) ?? true,(1...100).contains(i.quantity ?? 1),
                  (i.checks ?? []).count<=40,(i.checks ?? []).allSatisfy({label($0,180)}) else{throw err}
        }
        for l in listings {
            guard ids.contains(l.item),label(l.retailer,120),label(l.title,150),Self.link(l.url),Self.link(l.policy),l.specs.count<=1000,(1...500).contains(l.history.count),unique(l.history.map(\.id)) else{throw err}
            for p in l.history {guard WardrobeRules.day(p.day),Self.money(p.price),Self.money(p.sale),Self.money(p.shipping),(p.sale ?? p.price)<=p.price,p.stock.count<=100,p.sizes.count<=250,[nil,"Retailer lookup","User recorded"].contains(p.origin) else{throw err}}
        }
        let productIDs=Set(products.map(\.id)),paid=Set(expenses.compactMap(\.item))
        guard expenses.allSatisfy({label($0.name,150)&&Self.cats.contains($0.category)&&WardrobeRules.day($0.day)&&Self.money($0.total)&&$0.notes.count<=2000&&($0.item.map(ids.contains) ?? true)&&($0.product.map(productIDs.contains) ?? true)}),
              items.filter({$0.status=="Purchased"}).allSatisfy({paid.contains($0.id)}),items.filter({paid.contains($0.id)}).allSatisfy({["Purchased","Archived"].contains($0.status)}) else{throw err}
        var slots=Set<String>(), sourceDays=Set<String>()
        for e in entries {
            let key=[e.day,e.time,e.activity.trimmingCharacters(in:.whitespacesAndNewlines).lowercased(),e.source ?? ""].joined(separator:"|")
            if let source=e.source, !sourceDays.insert(e.day+"|"+source).inserted {throw err}
            guard slots.insert(key).inserted,WardrobeRules.day(e.day),Self.time(e.time),label(e.activity,140),label(e.title,220),e.notes.count<=2000,e.grooming.count<=1400,e.weather.count<=280,(e.source ?? "").count<=250,e.rotation.map(rotationIDs.contains) ?? true,
                  e.pieces.count<=24,unique(e.pieces.map(\.item)),e.pieces.allSatisfy({label($0.name,150)&&WardrobeRules.slots.contains($0.slot)}) else{throw err}
        }
        guard rotations.allSatisfy({label($0.name,140)&&WardrobeRules.day($0.start)&&WardrobeRules.day($0.end)&&$0.start<=$0.end}),
              occasions.allSatisfy({label($0.title,140)&&WardrobeRules.day($0.day)&&($0.entry.map(eventIDs.contains) ?? true)&&$0.steps.count<=40&&$0.steps.allSatisfy{label($0,220)}&&Set($0.done).isSubset(of:$0.steps)&&Self.money($0.budget)&&$0.shopping.count<=1000}) else{throw err}
        for p in products {guard label(p.name,150),label(p.kind,100),Self.day(p.purchased),Self.day(p.expiry),Self.day(p.replace),Self.money(p.price),p.quantity.count<=100,p.sensitivities.count<=1000,p.notes.count<=2000 else{throw err}}
        for t in maintenance {guard label(t.title,150),label(t.kind,80),WardrobeRules.day(t.day),Self.time(t.time),(0...365).contains(t.interval),Set(t.rest).isSubset(of:0...6),t.rest.count<7 else{throw err}}
        let s=settings
        guard (0...30).contains(s.itemRepeat),(0...90).contains(s.outfitRepeat),(1...60).contains(s.laundryDays),(50...100).contains(s.opacity),
              ["Off","Daily","Weekly"].contains(s.frequency),Set(s.alerts).isSubset(of:Self.alerts),(0...23).contains(s.quietFrom),(0...23).contains(s.quietUntil) else{throw err}
    }
    static func save(_ next:LifestyleBook,to d:inout LooksData)throws {
        let old=d.lifestylePlanner ?? initial(d)
        guard next.expenses==old.expenses else {throw StyleProfileIssue("Use purchase confirmation or the expense correction form.")}
        try next.validate()
        let live=Set((d.colourNotebook?.wardrobe ?? []).map(\.id)),oldEvents=Dictionary(uniqueKeysWithValues:old.entries.map{($0.id,$0)})
        let outfits=Set((d.wardrobeLedger?.outfits ?? []).map(\.id))
        for e in next.entries {
            let prior=oldEvents[e.id]
            guard Set(e.pieces.map(\.item)).subtracting(prior?.pieces.map(\.item) ?? []).isSubset(of:live),e.saved==prior?.saved || (e.saved.map(outfits.contains) ?? true) else {throw StyleProfileIssue("Choose existing wardrobe pieces and saved outfits.")}
        }
        let oldTasks=Dictionary(uniqueKeysWithValues:old.maintenance.map{($0.id,$0)}),routine=Set(d.tasks.map(\.id))
        for t in next.maintenance {
            let p=oldTasks[t.id]
            guard t.garment==p?.garment || (t.garment.map(live.contains) ?? true),t.routine==p?.routine || (t.routine.map(routine.contains) ?? true) else {throw StyleProfileIssue("Choose an existing garment or LOOKS X routine.")}
        }
        // Price history is append-only. A correction becomes a new observation.
        for l in old.listings {guard let n=next.listings.first(where:{$0.id==l.id}),n.item==l.item,n.history.starts(with:l.history) else{throw StyleProfileIssue("Keep the recorded listing history and add a dated observation.")}}
        d.lifestylePlanner=next
    }
    static func storeProduct(_ product:GroomingProduct,data d:inout LooksData)throws {
        var b=d.lifestylePlanner ?? initial(d)
        if let id=product.supply, !d.supplies.contains(where:{$0.id==id}) && !b.products.contains(where:{$0.id==product.id && $0.supply==id}) {throw StyleProfileIssue("The linked LOOKS X supply is unavailable.")}
        if let n=b.products.firstIndex(where:{$0.id==product.id}) {b.products[n]=product} else{b.products.append(product)}
        if let at=b.expenses.firstIndex(where:{$0.product==product.id}) {
            guard let amount=product.price,WardrobeRules.day(product.purchased) else{throw StyleProfileIssue("Keep the amount and date of the recorded purchase, or enter a corrected value.")}
            b.expenses[at].total=amount;b.expenses[at].day=product.purchased
        }else if let cost=product.price,!product.purchased.isEmpty {
            b.expenses.append(FashionExpense(id:UUID(),item:nil,garment:nil,product:product.id,name:product.name,category:"Grooming",season:"",day:product.purchased,total:cost,notes:"Grooming inventory purchase"))
        }
        try b.validate();d.lifestylePlanner=b
    }
    static func record(_ p:PurchaseInput, correction:Bool, data d:inout LooksData)throws {
        var b=d.lifestylePlanner ?? initial(d)
        guard WardrobeRules.day(p.day),money(p.total),cats.contains(p.category),WardrobeRules.text(p.name,150),p.notes.count<=2000 else {throw StyleProfileIssue("Enter the purchase date and actual PKR paid.")}
        if correction {
            guard let at=b.expenses.firstIndex(where:{$0.id==p.id}) else{throw StyleProfileIssue("Expense unavailable.")}
            var e=b.expenses[at];e.total=p.total;e.day=p.day;e.notes=p.notes;e.season=p.season;e.category=p.category;b.expenses[at]=e
            if let id=e.garment,let i=d.colourNotebook?.wardrobe.firstIndex(where:{$0.id==id}),var n=d.colourNotebook {var g=n.wardrobe[i],det=g.resolvedDetails;det.price=Double(p.total)/100;det.purchased=p.day;g.details=det;n.wardrobe[i]=g;d.colourNotebook=n}
            if let id=e.product,let i=b.products.firstIndex(where:{$0.id==id}) {b.products[i].price=p.total;b.products[i].purchased=p.day}
        } else {
            if b.expenses.contains(where:{$0.id==p.id || (p.item != nil && $0.item==p.item)}) {return}
            var e=FashionExpense(id:p.id,item:p.item,garment:nil,product:nil,name:p.name,category:p.category,season:p.season,day:p.day,total:p.total,notes:p.notes)
            if let key=p.item {
                guard let i=b.items.firstIndex(where:{$0.id==key}),!["Purchased","Archived","Reused"].contains(b.items[i].status) else {throw StyleProfileIssue("Choose an open shopping item.")}
                let item=b.items[i];e.name=item.name;e.category=item.category;b.items[i].status="Purchased"
                if item.category=="Grooming" {
                    e.product=key
                    b.products.append(GroomingProduct(id:key,name:item.name,kind:item.subtype,purchased:p.day,expiry:"",replace:"",quantity:"",sensitivities:"",notes:item.notes,price:p.total,supply:nil,archived:false))
                } else if !["Maintenance","Tailoring"].contains(item.category) {
                    var n=d.colourNotebook ?? ColourNotebook.initial(),det=WardrobeItemDetails()
                    guard !n.wardrobe.contains(where:{$0.id==key}) else{throw StyleProfileIssue("Wardrobe identifier already used.")}
                    det.category=["Top":"Tops","Trousers":"Trousers","Layer":"Winter clothing","Shoes":"Footwear"][item.role] ?? "Accessories"
                    if ["Kurta","Shalwar kameez","Waistcoat"].contains(item.subtype){det.category="Eastern clothing"}
                    det.subcategory=item.subtype;det.price=Double(p.total)/100;det.purchased=p.day;det.added=p.day;det.notes=item.notes;det.fabric=item.fabric;det.fit=item.fit
                    det.seasons=item.season.isEmpty ? []:[item.season];det.occasions=item.occasion.isEmpty ? []:[item.occasion]
                    n.wardrobe.append(GarmentColourRecord(details:det,id:key,role:item.role,name:item.name,hex:item.hex));d.colourNotebook=n;e.garment=key
                }
            }
            b.expenses.append(e)
        }
        try b.validate();d.lifestylePlanner=b
    }
}

