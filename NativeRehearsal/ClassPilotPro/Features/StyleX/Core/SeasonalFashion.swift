import Foundation

struct SeasonalSettings: Codable, Equatable {
    var season = "Winter", activity = "University", setting = "Mixed", commute = "Walk"
    var rain = "Dry", tolerance = "Balanced", lifestyle = "University, gym and cybersecurity learning", spending = "Student-friendly"
    var temperature = 16.0, humidity = 55.0, wind = 8.0
    var thresholds = [5.0,12,20,27,35]
    var airConditioned = false
    var neck = "Unmeasured", blur = 5.0
    static func initial(month:Int = Calendar.current.component(.month,from:Date())) -> Self {
        var s = Self()
        switch month {
        case 3,4: s.season="Spring"; s.temperature=22
        case 5,6: s.season="Summer"; s.temperature=33
        case 7...9: s.season="Monsoon"; s.temperature=30; s.humidity=78
        case 10: s.season="Autumn"; s.temperature=24
        default: break
        }
        return s
    }
    func validate() throws {
        guard (-50...60).contains(temperature), (0...100).contains(humidity), (0...200).contains(wind),
              thresholds.count == 5, thresholds.allSatisfy({(-45...55).contains($0)}),
              zip(thresholds,thresholds.dropFirst()).allSatisfy({$0.0 < $0.1}),
              ["Summer","Winter","Spring","Autumn","Monsoon"].contains(season), ["Indoor","Outdoor","Mixed"].contains(setting),
              ["Dry","Showers","Steady rain"].contains(rain), ["Balanced","Runs warm","Runs cold"].contains(tolerance),
              ["Walk","Cycle","Bus","Car"].contains(commute), ["University","Gym","Presentation","Interview","Everyday","Formal","Eid","Wedding"].contains(activity),
              ["Unmeasured","Shorter","Balanced","Longer"].contains(neck), (0...16).contains(blur),
              [lifestyle,spending].allSatisfy({ !$0.isEmpty && $0.count <= 150 }) else {throw StyleProfileIssue("Check seasonal conditions, comfort settings and rising temperature boundaries.")}
    }
}

struct SeasonalOutfitDetails: Codable, Equatable {
    var template, season, occasion, fit, explanation: String
    var fabrics: [String:String]
    var low, high: Double
    func validate() throws {
        guard [template,season,occasion,fit,explanation].allSatisfy({ !$0.isEmpty && $0.count <= 500 }),
              low <= high, low >= -50, high <= 60, Set(fabrics.keys).isSubset(of:ColourNotebook.roles),
              fabrics.values.allSatisfy({!$0.isEmpty && $0.count <= 150}) else {throw StyleProfileIssue("Check outfit details and temperature range.")}
    }
}

struct SeasonalTailorRequest: Decodable {
    var purpose, fabric, weight, fit, layering: String
    var numbers: [String:Double]
    static let purposes = ["Summer casual shirt","Winter shirt","Formal shirt","Chinos","Dress trousers","Linen trousers","Shalwar kameez","Kurta","Waistcoat","Blazer","Coat"]
    static let types: [TailorGarment] = [.shirt,.shirt,.shirt,.trousers,.trousers,.trousers,.suit,.kurta,.waistcoat,.blazer,.coat]
    func card(profile:StyleProfile) throws -> TailorCard {
        guard let i=Self.purposes.firstIndex(of:purpose), (1...100).contains(fabric.count),
              ["Light","Medium","Heavy"].contains(weight), ["Regular","Tailored","Relaxed"].contains(fit),
              ["Single layer","Over shirt","Over knit"].contains(layering) else {throw StyleProfileIssue("Check the seasonal fitting choices.")}
        let instructions=[
            ("Pin the untucked hem with arms raised. Leave air across the back.","بازو اٹھا کر دامن پن کریں۔ پشت پر ہوا کی گنجائش رکھیں۔"),
            ("Try the shirt over the intended undershirt before pinning the sleeve.","بنیان یا اندرونی قمیص کے اوپر آستین پن کریں۔"),
            ("Test the collar button with the intended tie and check the tucked tail seated.","ٹائی کے ساتھ کالر بند کریں اور بیٹھ کر دامن چیک کریں۔"),
            ("Walk and sit before pinning the chino taper.","چینو کا پائنچا پن کرنے سے پہلے چلیں اور بیٹھیں۔"),
            ("Set the crease, then pin the break over the formal shoe.","استری کی لکیر بنائیں اور رسمی جوتے کے ساتھ لمبائی پن کریں۔"),
            ("Check opacity and leave sitting ease in the loose weave.","کپڑے کی شفافیت دیکھیں اور بیٹھنے کی گنجائش رکھیں۔"),
            ("Pin both side slits seated and confirm the gather above the ankle.","بیٹھ کر دونوں چاک پن کریں اور ٹخنے پر چنٹیں دیکھیں۔"),
            ("Mark the kurta hem against the chosen straight trousers.","منتخب پتلون کے ساتھ کرتے کا دامن نشان لگائیں۔"),
            ("Check front overlap and armholes over the actual kameez.","اصل قمیص کے اوپر سامنے کی بندش اور بغل دیکھیں۔"),
            ("Baste the shoulder and lapel over the presentation shirt.","اصل قمیص پر کندھا اور لیپل کچی سلائی سے بٹھائیں۔"),
            ("Check seated coat length and reach over the intended winter layer.","سردیوں کی تہہ پر بیٹھ کر کوٹ کی لمبائی اور ہاتھ کی حرکت دیکھیں۔")]
        var card=try TailorRules.card(Self.types[i],profile:profile,numbers:numbers,unit:.cm)
        let bulk=weight=="Heavy" ? ("Baste bulky seams before narrowing.","موٹی سلائی پہلے کچی رکھیں۔") : weight=="Light" ? ("Check seam grin and opacity in daylight.","باریک کپڑے کی سلائی اور شفافیت دن کی روشنی میں دیکھیں۔") : ("Press a seam sample to check bulk.","نمونے کی سلائی استری کر کے موٹائی دیکھیں۔")
        let layer = layering=="Over knit" ? "سویٹر کے اوپر پہن کر کندھا اور بغل چیک کریں۔" : layering=="Over shirt" ? "قمیص کے اوپر پہن کر سینہ اور بغل چیک کریں۔" : "ایک تہہ پہن کر بیٹھیں اور ہاتھ آگے بڑھائیں۔"
        let cut = fit=="Relaxed" ? "ڈھیلی کٹ میں چلنے کی گنجائش برقرار رکھیں۔" : fit=="Tailored" ? "ہلکی شیپ پن کریں اور بیٹھ کر تصدیق کریں۔" : "سیدھی کٹ میں کمر اور سینے کی آسانی دیکھیں۔"
        card.text = [purpose+" · "+fabric,weight+" cloth · "+fit+" fit · "+layering,instructions[i].0,instructions[i].1,bulk.0,bulk.1,layer,cut,"",card.text].joined(separator:"\n")
        return card
    }
}

enum SeasonalWeather {
    static let cities = ["Lahore":(31.52,74.36),"Faisalabad":(31.42,73.08),"Multan":(30.16,71.52),"Rawalpindi":(33.57,73.02)]
    struct Reading: Decodable {
        let temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m: Double
    }
    static func observation(_ data:Data) throws -> [String:Any] {
        struct Response: Decodable { var current:Reading }
        let r=try JSONDecoder().decode(Response.self,from:data).current
        guard (-50...60).contains(r.temperature_2m),(0...100).contains(r.relative_humidity_2m),(0...200).contains(r.wind_speed_10m),r.precipitation>=0 else {throw StyleProfileIssue("Weather reading outside supported range.")}
        return ["temperature":r.temperature_2m,"humidity":r.relative_humidity_2m,"wind":r.wind_speed_10m,"rain":r.precipitation>2 ? "Steady rain" : r.precipitation>0 ? "Showers" : "Dry"]
    }
}
