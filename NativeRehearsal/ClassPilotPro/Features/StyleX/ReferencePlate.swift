import SwiftUI

struct ReferencePlate: View {
    let plate: StylePlate
    let caption: String
    @State private var hovering = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    @AppStorage("lifex.glass.motion") private var motion = GlassDefaults.motion
    init(plate: StylePlate, caption: String) { self.plate=plate; self.caption=caption }
    var body: some View {
        VStack(spacing: 5) {
            Canvas { context, size in
                let scale = min(size.width/180,size.height/180)
                context.translateBy(x:(size.width-180*scale)/2,y:0)
                context.scaleBy(x:scale,y:scale)
                for mark in plate.marks {
                    let path = Self.path(mark.d)
                    if mark.fill != "none" { context.fill(path,with:.color(color(mark.fill))) }
                    context.stroke(path,with:.color(color(mark.stroke)),style:StrokeStyle(lineWidth:CGFloat(mark.width),lineCap:.round,lineJoin:.round))
                }
            }.aspectRatio(1,contentMode:.fit).frame(maxHeight:190)
            Text(caption).font(.caption).foregroundColor(Ink.dim).multilineTextAlignment(.center)
        }
        .scaleEffect(hovering && !reduced ? 1 + 0.012 * GlassDefaults.unit(motion) : 1)
        .animation(reduced || motion <= 0 ? nil : .spring(response:0.28,dampingFraction:0.8),value:hovering)
        .onHover { hovering=$0 }
        .accessibilityElement(children:.ignore).accessibilityLabel(caption)
    }
    private func color(_ key: String) -> Color {
        switch key {
        case "skin": return Ink.adaptive(dark:0xCCB59C,light:0xEDDBC4)
        case "cloth": return Ink.adaptive(dark:0x4F706C,light:0xC1D8CA)
        case "shadow": return Color.brown.opacity(0.48)
        case "hair","Black": return Ink.rgb(0x332E2A)
        case "Matte brown": return Ink.rgb(0x644B3D)
        case "Medium brown": return Ink.rgb(0x855B3F)
        case "Silver": return Ink.rgb(0xB9C0C6)
        case "Gold": return Ink.rgb(0xB7954B)
        case "Tortoiseshell": return Ink.rgb(0x744A2B)
        case "Gunmetal": return Ink.rgb(0x505961)
        case "Charcoal": return Ink.rgb(0x474C51)
        case "shine": return Ink.rgb(0x99826C)
        case "accent": return Ink.adaptive(dark:0xD3ED81,light:0x9E4A1C)
        default: return Ink.adaptive(dark:0x303B3A,light:0x33463C)
        }
    }
    static func path(_ raw: String) -> Path {
        let tokens = raw.split(separator:" ")
        var i = 0, path = Path()
        func point() -> CGPoint {
            let x = Double(tokens[i]) ?? 0, y = Double(tokens[i+1]) ?? 0
            i += 2; return CGPoint(x:x,y:y)
        }
        while i < tokens.count {
            let op = tokens[i]; i += 1
            switch op {
            case "M": path.move(to:point())
            case "L": path.addLine(to:point())
            case "Q": let control = point(); path.addQuadCurve(to:point(),control:control)
            case "Z": path.closeSubpath()
            default: return path
            }
        }
        return path
    }
}
