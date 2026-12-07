import Foundation

enum BodyContour: String, Codable, CaseIterable {
    case trapezoid = "Trapezoid", rectangle = "Rectangle", triangle = "Triangle"
    case inverted = "Inverted triangle", oval = "Oval"
    var guidance: String {
        switch self {
        case .trapezoid: return "Keep the shoulder seam on the shoulder tip. Follow the waist lightly; a straight or gently tapered leg balances the upper body."
        case .rectangle: return "Try a softly structured shoulder and a small waist taper, with enough room to reach forward."
        case .triangle: return "Allow room through the seat and thigh. An open collar or a lightly structured upper layer can balance the lower half."
        case .inverted: return "Let the shoulders move freely. A quieter shoulder line and a straight or fuller leg balance upper-body width."
        case .oval: return "Try a clean vertical opening, a comfortable rise and enough room through the middle to sit without pulling."
        }
    }
}

enum LengthUnit: String, CaseIterable {
    case cm, inch = "in"
    func toCM(_ value: Double) -> Double { self == .cm ? value : value * 2.54 }
    func fromCM(_ cm: Double) -> Double { self == .cm ? cm : cm / 2.54 }
    func display(_ cm: Double) -> String { String(format: "%.2f %@", fromCM(cm), rawValue) }
}

struct MeasurementRecord: Codable, Equatable, Identifiable {
    var id = UUID()
    var date: Date
    var values: [String: Double]
}

extension StyleQuantity {
    var instruction: String {
        switch self {
        case .shoulders: return "Measure across the back from shoulder tip to shoulder tip. Record a width, in a relaxed stance."
        case .chest: return "Wrap the tape level around the fullest chest. Breathe normally and keep the tape comfortable."
        case .waist: return "Measure around the natural waist, after a normal exhale, without drawing the stomach in."
        case .hips: return "Stand with feet together and measure the full circumference at the widest seat."
        case .arms: return "With the arm relaxed, measure around the fullest upper arm. This is a circumference."
        case .neck: return "Measure around the base of the neck. Record the body reading before adding any collar ease."
        case .torso: return "Measure from the prominent bone at the back of the neck to the natural waist."
        case .legLength: return "For this guide, measure the inside leg from crotch to ankle bone, standing barefoot."
        default: return label
        }
    }
}

struct BodyReading {
    let contour: BodyContour?
    let explanation: String
    static func assess(_ p: StyleProfile) -> BodyReading {
        guard let chest = p[.chest], let waist = p[.waist], let hips = p[.hips], min(chest, waist, hips) > 0 else {
            return BodyReading(contour: nil, explanation: "Add chest, natural waist and full hip circumferences for a measurement-based estimate.")
        }
        let shape: BodyContour
        if waist >= max(chest, hips) * 1.04 { shape = .oval }
        else if chest >= hips * 1.14 { shape = .inverted }
        else if hips >= chest * 1.08 { shape = .triangle }
        else if chest >= hips * 1.03 && waist <= chest * 0.94 { shape = .trapezoid }
        else { shape = .rectangle }
        return BodyReading(contour: shape, explanation: String(format: "Chest / hips %.2f · waist / chest %.2f. This clothing heuristic compares circumferences. Across-back shoulder width is used for seam fitting.", chest / hips, waist / chest))
    }
}

extension StyleProfile {
    var measuredValues: [String: Double] {
        quantities.filter { key, _ in StyleQuantity.measurements.contains { $0.rawValue == key } }
    }
    var fitShape: String {
        if automaticShape != false, let estimate = BodyReading.assess(self).contour { return estimate.rawValue }
        return bodyShape
    }
    var fitGuidance: String {
        BodyContour.allCases.first { $0.rawValue.lowercased() == fitShape.lowercased() }?.guidance
            ?? "Start with comfortable shoulder and seat room, then test sitting, reaching and walking."
    }
}

// The points come from a user tracing a single, upright photo. No identity or health inference.
struct FacePoint: Equatable { let x: Double; let y: Double }
enum FaceRules {
    static let shapes = ["Diamond","Oval","Round","Square","Rectangle","Heart","Triangle"]
    static let landmarks = ["Left forehead","Right forehead","Left cheekbone","Right cheekbone","Left jaw corner","Right jaw corner","Central hairline","Chin tip"]
    static func estimate(points p: [FacePoint], angularJaw: Bool, pointedChin: Bool) throws -> (String, String) {
        guard p.count == 8, p.allSatisfy({ $0.x.isFinite && $0.y.isFinite }) else { throw StyleProfileIssue("Mark all eight points.") }
        let forehead = p[1].x - p[0].x, cheek = p[3].x - p[2].x, jaw = p[5].x - p[4].x, length = p[7].y - p[6].y
        guard min(forehead, cheek, jaw, length) > 0,
              max(p[0].y,p[1].y) < min(p[4].y,p[5].y),
              p[6].y < min(p[2].y,p[3].y), p[7].y > max(p[4].y,p[5].y) else {
            throw StyleProfileIssue("Check the left/right pairs and hairline-to-chin order, then mark the points again.")
        }
        let ratio = length / max(forehead, cheek, jaw)
        let shape: String
        if jaw > max(forehead, cheek) * 1.07 { shape = "Triangle" }
        else if forehead > jaw * 1.13 && forehead >= cheek * 0.97 && pointedChin { shape = "Heart" }
        else if cheek > max(forehead, jaw) * 1.06 { shape = "Diamond" }
        else if ratio > 1.45 { shape = angularJaw ? "Rectangle" : "Oval" }
        else if angularJaw { shape = "Square" }
        else { shape = ratio <= 1.25 ? "Round" : "Oval" }
        return (shape, String(format: "Estimated from this photo: forehead / cheeks %.2f, jaw / cheeks %.2f, length / width %.2f. Angle, hair and lens perspective can change the result.", forehead/cheek, jaw/cheek, ratio))
    }

    static func styling(_ face: String) -> String {
        switch face {
        case "Diamond": return "Keep some width at the temples. A textured crop, soft sideburn blend and short natural beard work with an open spread collar, browline frame and a rounded watch."
        case "Oval": return "Try a side part, even stubble and a medium spread collar. A rectangular frame and a simple chain follow the face length."
        case "Round": return "A little height on top and shorter sides add vertical lines. Try a short boxed beard, angular frames, a point collar and a narrow tie."
        case "Square": return "Soft texture on top and rounded beard corners echo the jaw gently. Try round frames, a soft button-down collar and a curved lapel pin."
        case "Rectangle": return "Keep more width at the sides and trim beard length at the chin. Try deeper frames, a spread collar and a horizontal tie clip."
        case "Heart": return "Try a soft fringe and fuller jaw coverage if growth permits. Light rims, a button-down collar and a small scarf balance the forehead."
        case "Triangle": return "Keep volume at the temples and sideburns neat. Browline frames, a wider collar and a pocket square draw interest upward."
        default: return "Choose a face shape to compare hair, beard, frame, collar and accessory options."
        }
    }
}
