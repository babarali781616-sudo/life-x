import Foundation

enum Seed {
    // Values per 100 g, generic USDA-style estimates, not a local laboratory analysis.
    static let foods: [Food] = [
        Food(id:"atta",name:"Whole-wheat atta (dry)",kcal:340,protein:13.2,carbs:72,fat:2.5,basis:"Dry weight; generic whole-wheat flour"),
        Food(id:"chicken",name:"Chicken breast (raw, boneless)",kcal:120,protein:22.5,carbs:0,fat:2.6,basis:"Raw skinless breast; other cuts differ"),
        Food(id:"fish",name:"Tilapia (raw) — placeholder fish",kcal:96,protein:20.1,carbs:0,fat:1.7,basis:"ONLY tilapia estimate. Replace for your fish species."),
        Food(id:"liver",name:"Chicken liver (raw)",kcal:119,protein:16.9,carbs:0.7,fat:4.8,basis:"Raw edible weight"),
        Food(id:"dahi",name:"Dahi / whole-milk yogurt",kcal:61,protein:3.5,carbs:4.7,fat:3.3,basis:"Plain cow-milk reference; buffalo/homemade may differ"),
        Food(id:"egg",name:"Boiled egg",kcal:155,protein:12.6,carbs:1.1,fat:10.6,basis:"50 g edible weight ≈ one large egg"),
        Food(id:"banana",name:"Banana",kcal:89,protein:1.1,carbs:22.8,fat:0.3,basis:"118 g peeled ≈ one medium banana"),
        Food(id:"dal",name:"Masoor daal (dry)",kcal:352,protein:24.6,carbs:63.4,fat:1.1,basis:"Dry weight before cooking"),
        Food(id:"peanut",name:"Peanuts",kcal:567,protein:25.8,carbs:16.1,fat:49.2,basis:"Edible kernels"),
        Food(id:"pumpkin",name:"Pumpkin kernels",kcal:559,protein:30.2,carbs:10.7,fat:49.1,basis:"Shelled kernels"),
        Food(id:"guava",name:"Guava",kcal:68,protein:2.6,carbs:14.3,fat:1,basis:"Raw edible fruit"),
        Food(id:"orange",name:"Orange",kcal:47,protein:0.9,carbs:11.8,fat:0.1,basis:"131 g peeled ≈ one medium orange"),
        Food(id:"veg",name:"Your vegetable mix",kcal:26,protein:2,carbs:5,fat:0.3,basis:"Palak 100:gajar 50:tomato 50:cauliflower 100; raw blend estimate"),
        Food(id:"ghee",name:"Ghee",kcal:900,protein:0,carbs:0,fat:100,basis:"Total added cooking fat; weigh grams")
    ]
    static let meals = ["Breakfast","Post-workout / Meal 2","Lunch","Snack","Dinner"]
    static func portions(meal: String, date: Date) -> [(String,Double)] {
        let rest = SuiteDay.weekend(date), weekday = Calendar.current.component(.weekday,from:date)
        let orange = [3,5,7].contains(weekday)
        let meat = [3,6].contains(weekday) ? "fish" : "chicken"
        switch meal {
        case meals[0]: return [("atta",rest ? 50:60),("egg",50),("banana",118)]
        case meals[1]: return [("atta",rest ? 80:110),(meat,75),("egg",50),("dahi",150),("banana",118)]
        case meals[2]: return [("atta",rest ? 90:120),("dal",50),("veg",150),(orange ? "orange":"guava",orange ? 131:100),("ghee",rest ? 5:10.5)]
        case meals[3]: return [(orange ? "peanut":"pumpkin",25),("banana",rest ? 59:118)]
        default: return [("atta",rest ? 80:110),(weekday == 7 ? "liver":meat,75),("veg",150),("dahi",150),("ghee",rest ? 5:10.5)]
        }
    }
    static let tasks: [RoutineTask] = {
        func parse(_ text: String, weekend: Bool) -> [RoutineTask] {
            text.split(separator:"\n").enumerated().map { i,line in
                let p = line.split(separator:"|",omittingEmptySubsequences:false).map(String.init)
                let hm = p[0].split(separator:":").compactMap { Int($0) }
                let title = p[2]
                var category = "Life"
                if title.contains("Deep Focus") { category = "Deep Focus" }
                else if title.lowercased().contains("study") || title.contains("Cybersecurity") { category = "Study" }
                else if title.contains("Gym") { category = "Training" }
                let meal = p.count > 4 && !p[4].isEmpty ? p[4] : nil
                if meal != nil { category = "Nutrition" }
                return RoutineTask(id:"\(weekend ? "rest":"train")-\(i)",title:title,start:hm[0]*60+hm[1],minutes:Int(p[1])!,detail:p[3],weekend:weekend,category:category,optional:title.contains("optional"),meal:meal)
            }
        }
        let weekday = """
06:00|10|Wake up + wuzu|Morning weight on selected days.|
06:10|10|Deep Focus — Fajr|Khushu aur tawajjoh. Match local masjid timings.|
06:20|60|Hostel chores + meal prep|Rotian, bartan, food packing.|
07:20|10|Morning daylight / walk|A comfortable short walk.|
07:30|30|Breakfast|Trifolic only as bottle/clinician directs; label review pending.|Breakfast
08:00|40|University study|DSA / calculus: active recall, phone away.|
08:40|20|Gym preparation + travel|Creatine 3 g pre-workout: your chosen schedule.|
09:00|60|Gym — resistance training|Follow Lift X. Record actual sets on returning.|
10:00|20|Return + wash/change|Freshen up; log workout in Lift X.|
10:20|20|Post-workout meal|75 g meat, egg, dahi, atta, banana.|Post-workout / Meal 2
10:40|30|University study|Assignments / practice problems.|
11:10|45|Cybersecurity practice|10 min revise + 25 min authorized lab + 10 min notes.|
11:55|10|Break + wuzu|Prayer preparation.|
12:05|10|Deep Focus — Zuhr|Placeholder: adjust locally; Friday reserve Jumu'ah and travel.|
12:15|20|University preparation|Bag, clothes, food packed.|
12:35|20|Lunch|Daal, vegetables, fruit and rotian.|Lunch
12:55|35|Travel + arrival buffer|Class at 1:30 PM.|
13:30|130|University classes|Coordinate prayer breaks.|
15:40|10|Deep Focus — Asr|Adjust to local prayer time; wuzu/travel extra.|
15:50|10|Class / transition|Prepare snack during an available break.|
16:00|15|Snack / class break|Banana + nuts/seeds.|Snack
16:15|55|University classes|Lectures and classwork.|
17:10|10|Deep Focus — Maghrib|Local prayer timetable takes priority.|
17:20|85|University classes|Lectures and classwork.|
18:45|10|Deep Focus — Isha|Match local masjid timetable.|
18:55|35|University classes|Last class block.|
19:30|30|Return to hostel|Commute buffer.|
20:00|40|Cook tomorrow's food|Portion and refrigerate promptly.|
20:40|20|Dinner|Trifolic only as bottle/clinician directs.|Dinner
21:00|15|Walk / social time|Relaxed break.|
21:15|25|Self-care + next-day prep|Clothes, bag, personal routine.|
21:40|20|Wind-down|Screens off, ready for sleep.|
22:00|480|Sleep|Protect the 8-hour sleep window.|
"""
        let weekend = """
06:00|10|Wake up + wuzu|Keep a steady waking time.|
06:10|10|Deep Focus — Fajr|Follow local prayer time.|
06:20|60|Hostel chores + meal prep|Prepare rest-day portions.|
07:20|10|Morning walk|Comfortable pace.|
07:30|30|Breakfast|Supplement directions must match your label.|Breakfast
08:00|90|University study|Assignments, revision, weak topics.|
09:30|45|Walk / chores / break|Recovery day; no resistance workout.|
10:15|5|Meal preparation|Meal 2 ready.|
10:20|20|Meal 2|Rest-day portions.|Post-workout / Meal 2
10:40|20|Break|Hydration, rest, tidy workspace.|
11:00|55|Cybersecurity practice|Authorized lab and notes.|
11:55|10|Break + wuzu|Prayer preparation.|
12:05|10|Deep Focus — Zuhr|Follow local prayer time.|
12:15|20|Personal time|Lunch prep / chores.|
12:35|20|Lunch|Rest-day meal.|Lunch
12:55|95|Free time / errands|Groceries, family, rest.|
14:30|60|Focused study|Saturday cybersecurity; Sunday university weak topics.|
15:30|10|Break + wuzu|Prayer preparation.|
15:40|10|Deep Focus — Asr|Follow local prayer time.|
15:50|10|Break|Snack ready.|
16:00|15|Snack|Nuts/seeds and half banana.|Snack
16:15|45|Gaming — optional|45-minute timer; finish on time, no extra match.|
17:00|10|Stop game + wuzu|Screen off; prayer preparation.|
17:10|10|Deep Focus — Maghrib|Follow local prayer time.|
17:20|75|Free time / weekly prep|Sunday: prepare next week.|
18:35|10|Wuzu / transition|Prayer preparation.|
18:45|10|Deep Focus — Isha|Follow local prayer time.|
18:55|65|Personal time / chores|Relax or cook early.|
20:00|40|Cook tomorrow's food|Portion and refrigerate.|
20:40|20|Dinner|Rest-day portions.|Dinner
21:00|15|Walk / social time|Relaxed break.|
21:15|25|Self-care + next-day prep|Maintain sleep routine.|
21:40|20|Wind-down|Screens off.|
22:00|480|Sleep|Protect the 8-hour sleep window.|
"""
        return parse(weekday,weekend:false) + parse(weekend,weekend:true)
    }()
    static func workout(_ date: Date) -> (String,[Exercise]) {
        func e(_ id:String,_ name:String,_ sets:Int,_ low:Int,_ high:Int,_ note:String = "Keep 1–3 clean reps in reserve.") -> Exercise { Exercise(id:id,name:name,sets:sets,low:low,high:high,note:note) }
        switch Calendar.current.component(.weekday,from:date) {
        case 2: return ("Push",[e("bench","Bench press",3,6,10),e("incline","Incline dumbbell press",2,8,12),e("lateral","Lateral raise",3,12,20),e("pushdown","Triceps pushdown",2,10,15),e("crunch","Cable crunch",2,10,15)])
        case 3: return ("Pull",[e("pulldown","Lat pulldown",3,8,12),e("supportedrow","Chest-supported row",3,8,12),e("rear","Reverse pec deck",2,12,20),e("dbcurl","Dumbbell curl",2,8,12),e("hammer","Hammer curl",2,10,15),e("wrist","Wrist extension",2,15,20)])
        case 4: return ("Legs A",[e("squat","Squat",3,6,10,"Technique first. Warm-up sets not logged as working sets."),e("rdl","Romanian deadlift",3,8,12),e("extension","Leg extension",2,10,15),e("curl","Leg curl",2,10,15),e("calf","Standing calf raise",3,10,15)])
        case 5: return ("Upper",[e("incline","Incline dumbbell press",3,8,12),e("fly","Cable fly",2,10,15),e("pulldown","Lat pulldown",2,8,12),e("row","Seated cable row",2,8,12),e("lateral","Lateral raise",2,12,20),e("overhead","Overhead triceps extension",2,10,15),e("cablecurl","Cable curl",2,10,15)])
        case 6: return ("Legs B + abs",[e("press","Leg press",3,10,15),e("curl","Seated leg curl",3,10,15),e("extension","Leg extension",2,10,15),e("seatedcalf","Seated calf raise",3,12,20),e("reversecrunch","Reverse crunch",2,10,20),e("crunch","Cable crunch",2,10,15)])
        default: return ("Recovery",[])
        }
    }
}
