import Foundation

extension DataSet {
    func validate() throws {
        func need(_ condition: Bool, _ message: String) throws {
            if !condition { throw InputError(message) }
        }
        var ids = Set<String>()
        func id(_ s: String) throws {
            try need(!s.clean.isEmpty && s.count <= 200 && ids.insert(s).inserted, "Missing or duplicate record ID ‘\(s.prefix(45))’.")
        }
        var dates = Set<String>()
        func day(_ s: String) throws {
            if dates.insert(s).inserted { try need(Day.date(s, zone: Day.utc.timeZone) != nil, "Invalid calendar date ‘\(s)’.") }
        }
        func amount(_ value: Int, positive: Bool) throws {
            try need(value >= (positive ? 1 : 0) && value <= Units.maxEntry, "An amount is outside the supported numeric range.")
        }
        func add(_ value: Int, to total: inout Int) throws {
            let (sum, overflow) = total.addingReportingOverflow(value)
            try need(!overflow, "The sum is too large to represent.")
            total = sum
        }
        try need((0...10000).contains(settings.defaultTargetBP), "Default attendance target must be between 0 and 100%.")
        try need(profiles.count == 2 && Set(profiles.map(\.id)) == Set(PersonID.allCases), "This backup must contain the two stable profiles once each.")
        for p in profiles {
            try need(!p.displayName.clean.isEmpty, "A profile name is empty.")
            if let mg = p.goalMg { try amount(mg, positive: true) }
        }
        for c in courses {
            try id(c.id)
            try need(!c.name.clean.isEmpty && (0...10000).contains(c.targetBP), "Invalid course name or target.")
            if let total = c.planned { try need((0...1_000_000_000).contains(total), "Invalid planned class count.") }
            for period in c.schedule {
                try id(period.id)
                try need((1...7).contains(period.weekday) && Day.validTime(period.time), "Invalid weekly schedule for \(c.name).")
            }
            for s in c.sessions { try id(s.id); try day(s.date) }
        }
        var spend = 0
        for m in meals {
            try id(m.id); try day(m.date); try amount(m.paisa, positive: false); try add(m.paisa, to: &spend)
            try need(Day.validTime(m.time) && m.createdAt.isFinite, "Invalid meal time.")
            try need(m.status == .ate ? m.source != .none : m.source == .none && m.paisa == 0, "A meal's source or cost conflicts with its eaten/skipped status.")
        }
        var occupied = Set<String>()
        var grams = 0
        for d in intakes {
            try id(d.id); try day(d.date); try amount(d.amountMg, positive: true); try add(d.amountMg, to: &grams)
            try need(Day.validTime(d.time) && d.createdAt.isFinite && d.updatedAt.isFinite, "Invalid intake time.")
            occupied.insert(d.personID.rawValue + d.date)
        }
        for s in skips {
            try id(s.id); try day(s.date)
            try need(s.createdAt.isFinite && occupied.insert(s.personID.rawValue + s.date).inserted, "Conflicting taken or skipped records for \(profile(s.personID).displayName) on \(s.date).")
        }
    }
}
