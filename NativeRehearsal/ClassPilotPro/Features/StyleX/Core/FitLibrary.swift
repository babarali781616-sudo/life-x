import Foundation

enum FitFamily: String, CaseIterable { case shirts = "Shirts", tees = "T-shirts", trousers = "Trousers" }
enum FitWeather: String, CaseIterable, Codable {
    case summer = "Hot summer", monsoon = "Humid monsoon", mild = "Mild winter", cold = "Cold winter", shoulder = "Spring and autumn"
    var advice: String {
        switch self {
        case .summer: return "Choose light, airy cloth. Leave room between fabric and skin, especially through the back and thigh."
        case .monsoon: return "Choose quick-drying fabric, a ventilated cut and a hem clear of puddles. Test mobility when the cloth is damp."
        case .mild: return "Try a light knit underneath. Check the armhole and seat with the actual layer in place."
        case .cold: return "Fit the outer layer over your thickest planned knit. Allow elbow movement; avoid compressing insulation."
        case .shoulder: return "Use medium-light cloth and a removable layer. Check that the outfit moves well both ways."
        }
    }
}
struct FitEntry: Identifiable {
    let name: String, note: String
    let width: Double
    var id: String { name }
    init(_ name: String, _ width: Double, _ note: String) { self.name = name; self.width = width; self.note = note }
}
enum FitLibrary {
    static func items(_ family: FitFamily) -> [FitEntry] {
        switch family {
        case .shirts: return [
            FitEntry("Slim fit",0.88,"Check button strain while sitting. Release the waist or try tailored fit if the placket gaps."),
            FitEntry("Tailored fit",0.96,"Follow the back lightly with darts; allow room to reach across a desk."),
            FitEntry("Regular fit",1.04,"A straighter side seam gives more ease over a vest. Check excess at the lower back."),
            FitEntry("Relaxed fit",1.13,"Balance the fuller chest with a shorter untucked hem and a tidy cuff."),
            FitEntry("Oversized fit",1.23,"A deliberate dropped shoulder works with a controlled sleeve and visible trouser line."),
            FitEntry("Oxford shirt",1.02,"A button-down collar and firm basket weave hold shape; try it both tucked and open over a tee."),
            FitEntry("Linen shirt",1.10,"Allow a little drape and movement. A relaxed untucked hem keeps air moving in Punjab heat."),
            FitEntry("Formal shirt",0.97,"Check neck comfort with the top button closed, a wrist-length cuff and enough tail to stay tucked."),
            FitEntry("Casual button-down",1.06,"Choose a hem around mid-fly for untucked wear; open the top button and test reach.")
        ]
        case .tees: return [
            FitEntry("Crew neck",1.0,"A close round neck frames the shoulders. A mid-biceps sleeve and medium jersey make a tidy outline."),
            FitEntry("V-neck",0.98,"Try a shallow V and a stable neck band. Keep enough chest room so the V lies flat."),
            FitEntry("Henley",1.02,"A short placket adds a vertical detail. Check the placket sits flat after moving your arms."),
            FitEntry("Polo",1.01,"A soft collar and ribbed sleeve suit campus. Check the sleeve band rests without biting."),
            FitEntry("Mock neck",1.0,"Choose a flexible neckline and a medium-weight knit. Check collar height when turning your head."),
            FitEntry("Athletic fit",0.92,"Allow extra chest and upper-arm room with a gentle torso taper. A stretch fabric should recover after movement."),
            FitEntry("Relaxed fit",1.15,"Look for a lightly dropped seam, an airy sleeve and enough structure to skim the torso.")
        ]
        case .trousers: return [
            FitEntry("Straight fit",1.02,"A consistent knee-to-ankle line balances a defined upper body."),
            FitEntry("Slim straight",0.92,"A close thigh with a straighter calf offers a neat leg; test a full seated stride."),
            FitEntry("Tapered fit",0.84,"Leave ease in the thigh and taper below the knee. Check that the hem passes over the heel."),
            FitEntry("Relaxed fit",1.13,"Allow seat and thigh drape while keeping the waistband stable."),
            FitEntry("Wide-leg fit",1.24,"Use a steady rise and enough inseam clearance to stop the hem dragging."),
            FitEntry("Pleated trousers",1.12,"Pleats should lie closed at rest and open when seated. Check the waistband without a belt."),
            FitEntry("Chinos",1.0,"Try a mid rise, comfortable thigh and slight break with campus shoes."),
            FitEntry("Jeans",0.99,"Allow for denim stiffness. Sit, squat gently and check the rise before choosing a tighter wash."),
            FitEntry("Cargo trousers",1.14,"Check thigh room with the pockets loaded. Use a controlled hem to balance pocket volume."),
            FitEntry("Formal trousers",1.03,"A clean crease and slight break suit dress shoes. Check pockets stay flat when seated.")
        ]
        }
    }
    static func suggested(_ family: FitFamily, profile: StyleProfile, weather: FitWeather) -> String {
        let dress = profile.styles.contains("Formal") || profile.occasions.contains("Weddings")
        let fuller = ["Triangle","Oval"].contains(profile.fitShape)
        switch family {
        case .shirts:
            if dress { return "Formal shirt" }
            if weather == .summer { return "Linen shirt" }
            if fuller || weather == .cold { return "Regular fit" }
            if profile.fitShape == "Trapezoid" { return "Tailored fit" }
            return "Oxford shirt"
        case .tees:
            if fuller || weather == .monsoon { return "Relaxed fit" }
            if dress || profile.styles.contains("Smart casual") { return "Polo" }
            return weather == .cold ? "Mock neck" : "Crew neck"
        case .trousers:
            if dress { return "Formal trousers" }
            if fuller { return "Pleated trousers" }
            if weather == .summer && profile.occasions.contains("Campus") { return "Chinos" }
            return "Straight fit"
        }
    }

    static func checkpoints(_ family: FitFamily) -> [(String,String)] {
        switch family {
        case .shirts: return [("Shoulder seam","For a set-in sleeve, meet the shoulder tip without overhang."),
            ("Chest","Button up and cross your arms. Look for a flat placket and free movement."),
            ("Waist taper","Sit down. The side seams should follow the torso without horizontal strain."),
            ("Shirt length","A tuck needs enough tail to stay in when reaching; an untucked hem should clear the seat."),
            ("Collar shape","Check the points lie flat and the closed neck allows comfortable movement."),
            ("Sleeve length","Bend the elbow; the cuff should return near the wrist bone."),
            ("Armhole","Lift each arm. A comfortable armhole lets the sleeve move without lifting the whole shirt."),
            ("Tuck","Compare the hem tucked and untucked with the actual trousers.")]
        case .tees: return [("Shoulder cut","Start at the shoulder tip for set-in sleeves; let a relaxed design drop intentionally."),
            ("Sleeve","Start around mid upper-arm and check room around the biceps."),
            ("Torso","Reach overhead, then sit. The hem should return to a comfortable spot around the upper hip."),
            ("Fabric weight","Light open jersey breathes in heat; medium jersey gives more structure and opacity.")]
        case .trousers: return [("Waist rise","Check the waistband stays level while sitting without a belt."),
            ("Thigh","Walk, sit and climb a step. Look for comfort through the seat and upper leg."),
            ("Ankle opening","Try with your actual shoes; the hem should fall freely around the ankle."),
            ("Break","Compare no break, slight break and a fuller fold over the shoe."),
            ("Inseam","Measure from crotch seam to hem on a well-fitting pair and confirm with footwear.")]
        }
    }
}

enum TailorGarment: String, Codable, CaseIterable {
    case shirt = "Shirt", trousers = "Trousers", jeans = "Jeans", blazer = "Blazer", coat = "Coat", waistcoat = "Waistcoat", kurta = "Kurta", suit = "Shalwar kameez"
    var lower: Bool { self == .trousers || self == .jeans }
    var fields: [String] {
        if lower { return ["Waist","Hips","Thigh","Inseam","Ankle opening"] }
        var list = ["Shoulders","Chest","Waist","Length","Collar"]
        if self != .waistcoat { list.append("Sleeve") }
        if self == .suit { list += ["Shalwar width","Inseam","Ankle opening"] }
        return list
    }
    var instructions: (String,String) {
        switch self {
        case .shirt: return ("Place the shoulder seam at the shoulder tip. Pin a light waist taper, check wrist-length sleeves, collar clearance and the hem tucked and untucked.","کندھے کی سلائی کندھے کے سرے پر رکھیں۔ کمر پر ہلکی شیپ دیں، آستین کلائی تک رکھیں اور کالر اور دامن پہن کر چیک کریں۔")
        case .trousers: return ("Fit the waist while seated. Leave thigh and seat room; pin the taper below the knee and check the ankle opening and break with shoes.","بیٹھ کر کمر دیکھیں۔ ران اور کولہے میں گنجائش دیں۔ گھٹنے کے نیچے سے پائنچا پن کریں اور جوتوں کے ساتھ لمبائی دیکھیں۔")
        case .jeans: return ("Test the denim seated before narrowing the leg. Check rise, seat, ankle opening and inseam after accounting for the fabric’s wash behaviour.","جینز بیٹھ کر چیک کریں۔ ران تنگ نہ ہو۔ کپڑے کی دھلائی کو مدنظر رکھتے ہوئے کمر کی اونچائی، پائنچا اور اندرونی لمبائی طے کریں۔")
        case .blazer: return ("Set the shoulder first. Button over the intended shirt, check chest ease and lapel roll, then pin the waist, sleeve and jacket length.","پہلے کندھا بٹھائیں۔ قمیص پر بٹن لگا کر سینے کی گنجائش اور لیپل دیکھیں۔ پھر کمر، آستین اور کوٹ کی لمبائی پن کریں۔")
        case .coat: return ("Fit over the thickest planned layer. Reach forward to check shoulder and chest room; mark sleeve and coat length at the fitting.","موٹی تہہ پر کوٹ پہنائیں۔ ہاتھ آگے کر کے کندھے اور سینے کی گنجائش دیکھیں۔ آستین اور کوٹ کی لمبائی نشان لگائیں۔")
        case .waistcoat: return ("Fit over the intended kurta or shirt. Check the armhole, shoulder width and chest; mark the front length to meet the waistband.","قمیص یا کُرتے پر واسکٹ پہنائیں۔ بغل، کندھا اور سینہ چیک کریں۔ سامنے کی لمبائی کمر بند تک نشان لگائیں۔")
        case .kurta: return ("Keep the shoulder natural and allow sitting ease through chest and hips. Agree the band collar, cuff, side slits and kurta length in person.","کندھا قدرتی رکھیں۔ سینے اور کولہوں پر بیٹھنے کی گنجائش دیں۔ بین کالر، کف، چاک اور کُرتے کی لمبائی پہن کر طے کریں۔")
        case .suit: return ("Mark kameez length, collar and sleeve on the wearer. Check side slits while sitting. Agree shalwar width, gathers and ankle opening before cutting.","قمیص کی لمبائی، کالر اور آستین پہن کر نشان لگائیں۔ بیٹھ کر چاک دیکھیں۔ کاٹنے سے پہلے شلوار کا گھیر، چُنٹیں اور پائنچا طے کریں۔")
        }
    }
}

struct TailorCard: Identifiable, Codable, Equatable {
    var id = UUID()
    var garment: TailorGarment
    var date = Date()
    var numbers: [String:Double]
    var text: String
}
enum TailorRules {
    static let urdu = ["Shoulders":"کندھے","Chest":"سینہ","Waist":"کمر","Hips":"کولہے","Thigh":"ران","Inseam":"اندرونی لمبائی","Ankle opening":"پائنچے کا گھیر","Length":"لباس کی لمبائی","Collar":"کالر","Sleeve":"آستین","Shalwar width":"شلوار کا گھیر","arms":"بازو کا گھیر","neck":"گردن","torso":"دھڑ"]
    static let matching: [String:StyleQuantity] = ["Shoulders":.shoulders,"Chest":.chest,"Waist":.waist,"Hips":.hips,"Inseam":.legLength,"Collar":.neck]
    static func card(_ garment: TailorGarment, profile: StyleProfile, numbers: [String:Double], unit: LengthUnit) throws -> TailorCard {
        guard Set(numbers.keys).isSubset(of: garment.fields), numbers.values.allSatisfy({ $0.isFinite && $0 > 0 && $0 <= 1000 }) else { throw StyleProfileIssue("Check the garment dimensions.") }
        var lines = ["\(profile.name) · \(garment.rawValue)", "Fitting card / درزی کی پرچی", "Self-reported measurements. Confirm on the wearer before cutting.", "ناپ صارف نے دیا ہے۔ کاٹنے سے پہلے پہننے والے سے تصدیق کریں۔", "", garment.instructions.0, garment.instructions.1, "", "Body / جسمانی ناپ"]
        let bodyLabels: [StyleQuantity:String] = [.shoulders:"کندھے",.chest:"سینہ",.waist:"کمر",.hips:"کولہے",.arms:"بازو",.neck:"گردن",.torso:"دھڑ",.legLength:"اندرونی لمبائی"]
        for key in StyleQuantity.measurements {
            let value = profile[key].map(unit.display) ?? "Unmeasured / ناپ باقی ہے"
            lines.append("\(key.rawValue.capitalized) / \(bodyLabels[key] ?? "") — \(value)")
        }
        lines += ["", "Finished garment / تیار لباس", "Use full circumferences for girths; shoulders are across-back width. / گھیر کا پورا ناپ اور کندھوں کی چوڑائی لیں۔"]
        for field in garment.fields {
            var row = "\(field) / \(urdu[field] ?? "") — "
            if let finished = numbers[field] {
                row += unit.display(finished)
                if let key = matching[field], let body = profile[key] {
                    let difference = finished - body
                    row += "  (garment − body / فرق \(unit.display(difference)))"
                    if [.chest,.waist,.hips,.neck].contains(key) && difference <= 0 {
                        row += " · Check room in the fitting / پہن کر گنجائش دیکھیں"
                    }
                }
            } else { row += "Confirm at fitting / پہن کر ناپ لیں" }
            lines.append(row)
        }
        if profile.fitShape.lowercased() == "trapezoid" {
            lines += ["Follow the natural shoulders and keep a comfortable waist; balance with a straight or gently tapered leg.",
                      "کندھا قدرتی اور کمر آرام دہ رکھیں۔ پائنچا سیدھا یا ہلکا سا تنگ رکھیں۔"]
        }
        return TailorCard(garment: garment, numbers: numbers, text: lines.joined(separator:"\n"))
    }
}
