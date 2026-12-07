import Foundation

/// Appearance observations supplement the shared StyleProfile. Its existing tone fields remain authoritative.
struct ColourTraits: Codable, Equatable {
    var hair = "", eyes = "", tanning = "", depth = "Unconfirmed", contrast = "Unconfirmed"
    var browContrast = "Unconfirmed", eyeContrast = "Unconfirmed", intensity = "Unconfirmed"
    var season = "", method = "Manual", confidence = "Unconfirmed", evidence = ""

    func validate() throws {
        guard [hair, eyes, tanning, depth, contrast, browContrast, eyeContrast, intensity, season, method, confidence, evidence]
            .allSatisfy({ $0.count <= 500 }) else { throw StyleProfileIssue("Colour observations must fit within 500 characters each.") }
    }
}

struct ColourSetRecord: Codable, Equatable {
    let id: UUID
    var name: String
    var category: String
    var colours: [String]
}
struct OutfitColourRecord: Codable, Equatable {
    let id: UUID
    var name: String
    var seasonal: SeasonalOutfitDetails?
    var harmony: String
    var colours: [String:String]
    var garments: [String:String]
}
struct GarmentColourRecord: Codable, Equatable {
    var details: WardrobeItemDetails?
    let id: UUID
    var role: String
    var name: String
    var hex: String
}
struct CapsuleSettings: Codable, Equatable {
    var laundryDays: Int?
    var kind = "Minimalist wardrobe", style = "Minimalist"
    var count = 8
    var preferred: [String] = []
    var budget: Double?
    var quote: Double?
}
struct ColourNotebook: Codable, Equatable {
    var favourites: [String] = []
    var tested: [String] = []
    var palettes: [ColourSetRecord] = []
    var outfits: [OutfitColourRecord] = []
    var wardrobe: [GarmentColourRecord] = []
    var capsule = CapsuleSettings()
    var neutral = false
    var weather = "Summer"
    var photoID: UUID?
    static let roles = ["Top","Trousers","Layer","Shoes","Belt","Watch","Glasses","Bag"]

    /// Starting weather for the Pakistan guide. Any saved choice takes precedence.
    static func initial(month: Int = Calendar.current.component(.month, from:Date())) -> Self {
        var value = Self()
        switch month {
        case 7...9: value.weather = "Monsoon"
        case 11, 12, 1, 2: value.weather = "Winter"
        default: value.weather = "Summer"
        }
        return value
    }

    func validate() throws {
        func isHEX(_ s: String) -> Bool {
            let b = Array(s.utf8)
            return b.count == 7 && b[0] == 35 && b.dropFirst().allSatisfy { (48...57).contains($0) || (65...70).contains($0) }
        }
        func text(_ s: String) -> Bool { !s.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && s.count <= 150 }
        func list(_ a: [String], _ max: Int) -> Bool { a.count <= max && a.allSatisfy(isHEX) }
        for outfit in outfits { try outfit.seasonal?.validate() }
        let roles = Set(Self.roles)
        guard list(favourites,400), list(tested,400), palettes.count <= 350, outfits.count <= 500, wardrobe.count <= 3000,
              Set(palettes.map(\.id)).count == palettes.count, Set(outfits.map(\.id)).count == outfits.count, Set(wardrobe.map(\.id)).count == wardrobe.count,
              palettes.allSatisfy({ text($0.name) && text($0.category) && !$0.colours.isEmpty && list($0.colours,64) }),
              outfits.allSatisfy({ text($0.name) && text($0.harmony) && Set($0.colours.keys) == roles && $0.colours.values.allSatisfy(isHEX) && Set($0.garments.keys).isSubset(of:roles) && $0.garments.values.allSatisfy(text) }),
              wardrobe.allSatisfy({ roles.contains($0.role) && text($0.name) && isHEX($0.hex) }),
              (1...60).contains(capsule.count), (1...21).contains(capsule.laundryDays ?? 4), list(capsule.preferred,64), text(capsule.kind), text(capsule.style),
              [capsule.budget,capsule.quote].compactMap({$0}).allSatisfy({ $0.isFinite && $0 >= 0 && $0 <= 100_000_000 }),
              ["Summer","Winter","Monsoon"].contains(weather) else {
            throw StyleProfileIssue("Check your colour codes, garment names, budget and collection sizes.")
        }
    }
}

struct ColourProfileEdit: Decodable {
    var complexion: String, skinTone: String, undertone: String
    var styles: [String]
    var traits: ColourTraits
    func applying(to current: StyleProfile) throws -> StyleProfile {
        var next = current
        next.complexion = complexion
        next.skinTone = skinTone
        next.undertone = undertone
        next.styles = styles
        next.colourTraits = traits
        try next.validate()
        return next
    }
}

extension StyleProfile {
    var frameFinishes: [String] {
        switch undertone.trimmingCharacters(in:.whitespacesAndNewlines).lowercased() {
        case "warm": return ["Matte brown","Tortoiseshell","Gold","Medium brown"]
        case "cool": return ["Charcoal","Gunmetal","Silver","Black"]
        case "olive": return ["Tortoiseshell","Gunmetal","Matte brown","Silver"]
        default: return ["Matte brown","Charcoal","Silver","Gold"]
        }
    }
}

/// Projection shared by the colour interface and offline integration tests.
enum ColourViewState {
    private static func object<T:Encodable>(_ value:T) throws -> Any {
        try JSONSerialization.jsonObject(with: JSONEncoder().encode(value))
    }
    static func state(_ profile:StyleSnapshot, _ looks:LooksSnapshot, dark:Bool, glass:Double, solid:Bool, reduceMotion:Bool, seasonal:Bool = false, wardrobe:Bool = false, stylist:Bool = false) throws -> [String:Any] {
        let p = profile.profile
        let identity: [String:Any] = ["name":p.name, "gender":p.gender, "age":p[.age].map { String(Int($0)) } ?? "",
            "location":p.location, "body":p.fitShape, "face":p.faceShape, "provisional":p.reassessFace,
            "complexion":p.complexion,"skinTone":p.skinTone,"undertone":p.undertone,"traits":try object(p.colourTraits ?? ColourTraits()),
            "styles":p.styles,"choices":StyleProfile.fashionChoices,"frames":p.frameFinishes]
        var state: [String:Any] = ["profile":identity,"notebook":try object(looks.data.colourNotebook ?? ColourNotebook.initial()),
                "profileRev":profile.revision?.uuidString ?? "", "bookRev":looks.revision.uuidString,
                "theme":dark ? "dark" : "light","glass":glass,
                "solid":solid, "reduceMotion":reduceMotion]
        if stylist {
            let d=looks.data
            if let planner=d.lifestylePlanner {state["shopping"]=try object(planner)}
            if let radar=d.fashionRadar { state["radar"] = try object(radar) }
            state["stylist"] = try object(d.stylistBook ?? StylistBook())
            state["groom"] = ["hairline":d.hairline,"density":d.density,"texture":d.texture,"length":d.hairLength,"beard":d.beardPreference,"selected":d.selected,"maintenance":d.maintenance,"lifestyle":d.lifestyle,"routine":d.tasks.map(\.title),"linked":d.tasks.filter{$0.disciplineID != nil}.map(\.title)] as [String:Any]
            state["lookChoices"] = [
                "hair": LooksLibrary.ranked(LooksLibrary.hair,for:LooksLibrary.hairTags(p,d)).first?.name ?? "",
                "beard": LooksLibrary.ranked(LooksLibrary.beard,for:[d.growth,d.beardPreference,p.faceShape]).first?.name ?? "",
                "frames": LooksLibrary.ranked(LooksLibrary.eyewear,for:[p.faceShape]).first?.name ?? ""]
            state["fitGuidance"] = p.fitGuidance
            state["bodyEvidence"] = BodyReading.assess(p).explanation
            state["spendingLimit"] = d.spendingLimit as Any? ?? NSNull()
        }
        if wardrobe {
            state["ledger"] = try object(looks.data.wardrobeLedger ?? WardrobeLedger())
            state["itemDefaults"] = try object(WardrobeItemDetails())
            state["bodyMeasures"] = p.measuredValues
        }
        if seasonal || wardrobe {
            state["seasonal"] = try object(looks.data.seasonalSettings ?? SeasonalSettings.initial())
            state["height"] = p[.height] ?? 0
            state["occupation"] = p.occupation
            state["budget"] = p.budget
            state["tailorChoices"] = SeasonalTailorRequest.purposes
            state["tailorFields"] = SeasonalTailorRequest.types.map(\.fields)
            state["cardCount"] = looks.data.cards.count
        }
        return state
    }
}
