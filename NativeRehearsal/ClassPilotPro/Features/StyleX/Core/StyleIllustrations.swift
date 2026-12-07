import Foundation

// Shared vector plates for the native canvas and the offline reference preview.
struct StyleMark {
    var d: String
    var fill: String
    var stroke: String
    var width: Double
    init(_ d: String, _ fill: String = "none", _ stroke: String = "ink", _ width: Double = 1.8) {
        self.d = d; self.fill = fill; self.stroke = stroke; self.width = width
    }
}
enum StylePlate {
    case body(String,String), face(String), hair(String,String), beard(String,String), glasses(String,String), fit(FitFamily,FitEntry,String), grooming(String)
    static func outline(_ pts: [(Double,Double)]) -> String {
        pts.enumerated().map { "\($0.offset == 0 ? "M" : "L") \($0.element.0) \($0.element.1)" }.joined(separator:" ") + " Z"
    }
    private func face(_ shape: String) -> [StyleMark] {
        let widths: (Int,Int,Int,Int)
        switch shape {
        case "Diamond": widths = (28,42,26,7)
        case "Heart": widths = (41,39,23,6)
        case "Triangle": widths = (28,34,42,14)
        case "Square": widths = (37,39,38,24)
        case "Rectangle": widths = (33,34,32,19)
        case "Round": widths = (32,42,35,16)
        default: widths = (34,37,29,12)
        }
        let (f,c,j,k) = widths
        let chin = shape == "Rectangle" ? 139 : shape == "Round" ? 119 : 130
        return [StyleMark("M 66 160 Q 76 150 75 122 L 105 122 Q 104 150 115 160","skin"),
                StyleMark("M 29 178 Q 34 167 69 156 Q 90 172 112 156 Q 144 165 151 178","cloth"),
                StyleMark("M \(90-f) 62 Q \(90-f) 32 90 30 Q \(90+f) 32 \(90+f) 62 L \(90+c) 82 Q \(90+c) 96 \(90+j) 109 Q \(90+k) \(chin) 90 \(chin) Q \(90-k) \(chin) \(90-j) 109 Q \(90-c) 96 \(90-c) 82 Z","skin"),
                StyleMark("M 66 74 Q 73 69 81 74 M 99 74 Q 107 69 114 74 M 68 80 Q 75 83 80 79 M 100 79 Q 107 83 112 80 M 90 80 L 87 93 Q 89 96 94 94 M 81 105 Q 90 108 99 105","none","ink",1.2)]
    }
    var marks: [StyleMark] {
        switch self {
        case .body(let name,let focus):
            let dims: (Int,Int,Int)
            switch name { case "Triangle": dims=(28,25,37); case "Oval": dims=(31,38,34); case "Rectangle": dims=(31,28,30); case "Inverted triangle": dims=(42,24,26); default: dims=(36,25,29) }
            let (s,w,h) = dims
            var m = [StyleMark("M 79 34 Q 72 13 90 11 Q 108 13 101 34 Q 91 47 79 34 Z","skin"),
                StyleMark("M 82 38 L 81 44 L \(90-s) 49 L \(80-s) 85 L \(80-s) 104 L \(86-s) 105 L \(96-s) 71 L \(90-w) 88 L \(90-h) 106 L 70 168 L 82 168 L 90 116 L 98 168 L 110 168 L \(90+h) 106 L \(90+w) 88 L \(84+s) 71 L \(94+s) 105 L \(100+s) 104 L \(100+s) 85 L \(90+s) 49 L 99 44 L 98 38","cloth")]
            let guides = ["shoulders":(49,s),"chest":(65,s-4),"waist":(89,w),"hips":(104,h),"neck":(41,10),"arms":(72,s+4),"torso":(80,w),"legLength":(140,15)]
            if let (y,half) = guides[focus] {
                let d: String
                if focus == "legLength" { d = "M 90 113 L 81 166" }
                else if focus == "torso" { d = "M 90 45 L 90 89" }
                else if focus == "arms" { d = "M \(83-half) 72 L \(96-half) 75" }
                else { d = "M \(90-half) \(y) L \(90+half) \(y)" }
                m.append(StyleMark(d,"none","accent",3.6))
            }
            return m
        case .face(let shape): return face(shape)
        case .hair(let name,let angle):
            let index = LooksLibrary.hair.firstIndex(where:{$0.name == name}) ?? 0
            let tops = [26,20,32,25,18,22,24,23,18,34,15]
            let fringes = [61,74,58,46,50,48,55,53,66,48,77]
            let top = tops[index], fringe = fringes[index]
            let tapered = [3,5,6,7,9].contains(index)
            let side = index == 10 ? 91 : tapered ? 62 : 73
            if angle == "Back" {
                let nape = index == 10 ? 114 : (tapered ? 86 : 96)
                return [StyleMark("M 67 155 L 75 113 Q 49 98 52 69 Q 48 31 89 27 Q 134 28 128 73 Q 130 101 106 116 L 116 155","skin"),
                        StyleMark("M 51 75 Q 43 \(top) 89 \(top) Q 139 \(top) 129 77 Q 124 \(nape) 111 \(nape+8) Q 89 \(nape+17) 67 \(nape+8) Q 54 \(nape) 51 75 Z","hair"),
                        StyleMark("M 65 66 Q 68 \(top+9) 87 \(top+8) M 88 81 Q 92 47 105 \(top+10) M 109 78 Q 115 62 119 47","none","shine",1.2)]
            }
            if angle == "Side" {
                return [StyleMark("M 68 156 L 72 116 Q 48 102 51 66 Q 49 27 92 28 Q 121 27 119 64 L 120 77 L 131 87 L 120 92 Q 123 111 106 119 L 103 143 L 118 154","skin"),
                        StyleMark("M 50 81 Q 41 \(top) 80 \(top) Q 105 \(top-8) 127 \(top+12) Q 129 \(fringe-8) 118 \(fringe) Q 104 43 82 63 Q 71 65 68 \(side+14) L 54 \(side+20) Z","hair"),
                        StyleMark("M 72 83 Q 76 73 82 81 Q 84 90 77 93 M 105 74 L 114 73 M 73 53 Q 87 37 104 38","none","ink",1.4)]
            }
            var m = face("Oval")
            let textured = [0,1,2,8].contains(index)
            let edge = textured ? "L 115 \(fringe-7) L 108 \(fringe+1) L 104 \(fringe-4) L 97 \(fringe+2) L 91 \(fringe-3) L 82 \(fringe+1) L 76 \(fringe-4) L 66 \(fringe)" : "Q 98 \(fringe-15) 66 \(fringe)"
            m.append(StyleMark("M 52 \(side) Q 43 \(top+4) 69 \(top) Q 93 \(top-12) 118 \(top+2) Q 134 \(top+14) 127 \(side) L 122 \(fringe) \(edge) L 56 \(side) Z","hair"))
            if index != 9 { m.append(StyleMark("M 61 \(fringe-10) Q 69 \(top+7) 86 \(top+3) M 80 \(fringe-12) Q 92 \(top+6) 105 \(top+5)","none","shine",1.6)) }
            return m
        case .beard(let name,let focus):
            let index = LooksLibrary.beard.firstIndex(where:{$0.name == name}) ?? 0
            var m = face("Diamond")
            if index > 0 {
                let bottom = [0,129,132,135,139,139,153][index]
                if index == 5 { m.append(StyleMark("M 78 107 Q 90 102 102 107 L 100 125 L 90 138 L 80 125 Z","hair")) }
                else {
                    m.append(StyleMark("M 51 84 Q 66 104 81 108 Q 90 113 100 108 Q 115 102 129 84 Q 125 116 104 \(bottom-4) Q 91 \(bottom+4) 77 \(bottom-4) Q 54 116 51 84 Z",index < 3 ? "shadow" : "hair"))
                }
                m.append(StyleMark("M 80 103 Q 89 99 100 104","none","hair",3))
            }
            let lines = ["Cheek line":"M 53 87 Q 68 103 78 105","Neckline":"M 71 127 Q 90 141 110 126","Sideburns":"M 53 76 L 55 88","Moustache":"M 80 104 Q 90 100 100 104","Length":"M 91 119 L 91 139"]
            if let d = lines[focus] { m.append(StyleMark(d,"none","accent",3)) }
            return m
        case .glasses(let style,let hue):
            var m = face("Diamond")
            let round = style == "Round", aviator = style == "Aviators", square = style == "Square"
            let r = round ? 17 : 9, depth = aviator ? 27 : round ? 24 : 17
            for x in [54,95] {
                m.append(StyleMark("M \(x+2) 71 Q \(x+14) \(round ? 61 : 68) \(x+33) 71 Q \(x+38) 75 \(x+31) \(73+depth) Q \(x+r) \(square ? 73+depth : 77+depth) \(x+4) \(72+depth-3) Q \(x-1) 78 \(x+2) 71 Z","none",hue,style == "Wayfarer-style" ? 4.2 : 2.4))
                if style == "Browline" { m.append(StyleMark("M \(x) 72 Q \(x+15) 65 \(x+34) 71","none",hue,5)) }
            }
            m.append(StyleMark("M 88 75 Q 92 71 96 75 M 48 70 L 56 74 M 128 74 L 134 69","none",hue,2.4))
            if aviator { m.append(StyleMark("M 87 69 L 96 69","none",hue)) }
            return m
        case .fit(let family,let item,let focus):
            let w = Int(item.width * 32)
            var m: [StyleMark]
            if family == .trousers {
                m = [StyleMark("M 63 26 L 117 26 L 124 63 L \(98+w/2) 164 L \(100-w/3) 164 L 90 79 L \(80+w/3) 164 L \(82-w/2) 164 L 57 63 Z","cloth"),
                     StyleMark("M 62 34 L 118 34 M 90 34 L 90 64 M 67 36 Q 64 51 58 55 M 113 36 Q 117 51 122 55")]
                if item.name.contains("Cargo") { m.append(StyleMark("M 58 82 L 74 84 L 73 99 L 59 98 Z","cloth")) }
                if item.name.contains("Pleated") { m.append(StyleMark("M 74 35 L 70 66 M 107 35 L 111 66")) }
            } else {
                let end = family == .shirts ? 126 : 79
                let hem = item.name.contains("Oversized") ? 148 : 139
                m = [StyleMark("M 75 36 Q 90 44 105 36 L \(90+w) 44 L \(101+w) \(end) L \(90+w) \(end+3) L \(85+w) 67 L \(86+w) \(hem) Q 90 \(hem+10) \(94-w) \(hem) L \(95-w) 67 L \(90-w) \(end+3) L \(79-w) \(end) L \(90-w) 44 Z","cloth")]
                if family == .shirts || item.name == "Polo" {
                    m.append(StyleMark("M 75 36 L 88 44 L 78 54 L 70 40 M 105 36 L 92 44 L 102 54 L 110 40 M 90 44 L 90 \(family == .shirts ? hem : 65)"))
                } else if item.name == "V-neck" { m.append(StyleMark("M 75 36 L 90 55 L 105 36")) }
                else { m.append(StyleMark("M 75 36 Q 90 60 105 36")) }
                if item.name == "Henley" { m.append(StyleMark("M 90 48 L 90 64")) }
                if item.name == "Mock neck" { m.append(StyleMark("M 75 36 L 76 29 Q 90 34 104 29 L 105 36 Z","cloth")) }
            }
            let lines = ["Shoulder seam":"M 104 37 L 122 45","Shoulder cut":"M 104 37 L 122 45","Chest":"M 61 65 L 119 65","Waist taper":"M 62 100 L 118 100","Shirt length":"M 90 55 L 90 139","Collar shape":"M 75 37 L 87 46 L 79 53","Sleeve length":"M 127 53 L 135 126","Armhole":"M 119 44 Q 113 58 119 70","Tuck":"M 62 126 Q 90 133 119 126","Sleeve":"M 122 47 L 132 80","Torso":"M 90 56 L 90 137","Fabric weight":"M 71 104 Q 78 116 84 106","Waist rise":"M 90 29 L 90 75","Thigh":"M 59 70 L 84 72","Ankle opening":"M 98 162 L 115 162","Break":"M 97 156 Q 108 167 117 157","Inseam":"M 91 80 L 97 162"]
            if let d = lines[focus] { m.append(StyleMark(d,"none","accent",3)) }
            return m
        case .grooming(let focus):
            switch focus {
            case "Beard maintenance": return StylePlate.beard("Natural short beard","Sideburns").marks
            case "Hair grooming","Grooming equipment":
                var m = [StyleMark("M 32 74 Q 33 62 43 62 L 144 62 Q 151 65 150 77 L 34 83 Z","cloth")]
                for x in stride(from:42,through:140,by:7) { m.append(StyleMark("M \(x) 79 L \(x-2) 106","none","ink",3)) }
                return m
            case "Oral hygiene": return [StyleMark("M 35 116 L 109 64 L 131 61 L 139 68 L 114 80 L 42 124 Z","cloth"),StyleMark("M 109 64 L 105 55 M 115 63 L 111 53 M 121 62 L 117 52 M 127 61 L 123 51","none","accent",4)]
            case "Clothing cleanliness": return [StyleMark("M 80 58 Q 77 40 90 40 Q 107 40 103 54 L 90 66 L 90 76 L 149 108 Q 157 118 143 120 L 37 120 Q 22 118 34 108 L 90 76","none","ink",4)]
            case "Nail care": return [StyleMark("M 61 121 L 100 61 Q 115 47 124 61 L 85 130 Q 61 146 61 121 Z","cloth"),StyleMark("M 63 118 L 117 77 L 126 82 L 75 126 Z","skin"),StyleMark("M 104 60 L 120 66","none","accent",4)]
            case "Foot care": return [StyleMark("M 76 42 L 117 42 L 106 103 Q 102 112 75 135 Q 57 146 45 135 Q 36 124 52 113 L 70 98 Z","cloth"),StyleMark("M 76 52 L 114 52 M 71 100 Q 82 100 85 114")]
            case "Fragrance": return [StyleMark("M 63 77 L 78 72 L 78 57 L 103 57 L 103 72 L 118 77 L 118 133 L 63 133 Z","cloth"),StyleMark("M 77 53 L 77 43 L 103 43 L 103 53 Z","skin"),StyleMark("M 63 91 L 117 91 M 63 117 L 117 117 M 105 45 L 130 39","none","accent",3)]
            case "Lip care","Deodorant": return [StyleMark("M 72 80 L 108 80 L 108 140 L 72 140 Z","cloth"),StyleMark("M 75 79 L 75 59 Q 76 36 90 37 Q 108 39 105 59 L 105 79 Z","skin"),StyleMark("M 73 122 L 107 122","none","accent",3)]
            default: return [StyleMark("M 50 54 Q 76 37 99 54 L 109 63 L 66 86 Z","cloth"),StyleMark("M 69 91 L 60 108 M 84 86 L 73 110 M 99 80 L 90 102 M 63 118 L 58 130 M 81 115 L 74 131","none","accent",3)]
            }
        }
    }
}
