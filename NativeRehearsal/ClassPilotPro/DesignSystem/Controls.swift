import SwiftUI
import Foundation
import AppKit

enum Ink {
    static func rgb(_ n: Int) -> Color {
        Color(.sRGB, red: Double((n >> 16) & 255)/255, green: Double((n >> 8) & 255)/255, blue: Double(n & 255)/255, opacity: 1)
    }
    static func adaptive(dark: Int, light: Int) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let n = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: CGFloat((n >> 16) & 255) / 255,
                           green: CGFloat((n >> 8) & 255) / 255, blue: CGFloat(n & 255) / 255, alpha: 1)
        })
    }
    static let bg = adaptive(dark: 0x090D13, light: 0xF4F4ED), side = bg
    static let panel = adaptive(dark: 0x121923, light: 0xFFFFFF)
    static let raised = adaptive(dark: 0x18212D, light: 0xEDF1E8)
    static let line = adaptive(dark: 0x26303C, light: 0xB6C1B5)
    static let text = adaptive(dark: 0xF5F7FA, light: 0x17241E)
    static let dim = adaptive(dark: 0x94A3B8, light: 0x48594F)
    static let mint = adaptive(dark: 0xB9F667, light: 0x355F1F)
    static let blue = rgb(0x77B4FF), amber = adaptive(dark: 0xF2BE6A, light: 0x825114), red = rgb(0xF37E87)
    static func state(_ state: DayState) -> Color { state == .taken ? mint : state == .skipped ? amber : dim }
    static func course(_ r: AttendanceReport) -> Color { r.below ? red : r.near ? amber : r.held == 0 ? dim : mint }
}

// LIFE X Glass: appearance-only preferences, separate from any record store.
// The material and motion use APIs available on the macOS 13 deployment target.
enum GlassDefaults {
    static let amount = 0.68
    static let edge = 0.60
    static let radius = 20.0
    static let motion = 0.45
    static let quality = "Balanced"
    static func unit(_ value: Double, fallback: Double = 0) -> Double {
        value.isFinite ? min(1, max(0, value)) : fallback
    }
}

struct GlassBackdrop: View {
    @AppStorage("lifex.glass.amount") private var amount = GlassDefaults.amount
    @Environment(\.accessibilityReduceTransparency) private var reduced
    var body: some View {
        let intensity = reduced ? 0 : GlassDefaults.unit(amount)
        ZStack {
            Ink.bg
            LinearGradient(colors: [Ink.adaptive(dark: 0x0D3342, light: 0xDCECE8).opacity(intensity),
                                    Ink.adaptive(dark: 0x12162D, light: 0xF1F1EB).opacity(intensity),
                                    Ink.adaptive(dark: 0x273B26, light: 0xE4EDCF).opacity(intensity * 0.7)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [Ink.rgb(0x73CCB6).opacity(intensity * 0.19), .clear],
                           center: .topTrailing, startRadius: 12, endRadius: 650)
        }.allowsHitTesting(false)
    }
}

struct GlassSurface: ViewModifier {
    var base: Color = Ink.panel
    var tint: Color = .white
    var compact = false
    var largeSurface = false
    @AppStorage("lifex.glass.amount") private var amount = GlassDefaults.amount
    @AppStorage("lifex.glass.edge") private var edge = GlassDefaults.edge
    @AppStorage("lifex.glass.radius") private var radius = GlassDefaults.radius
    @AppStorage("lifex.glass.quality") private var quality = GlassDefaults.quality
    @Environment(\.accessibilityReduceTransparency) private var reduced

    init(base: Color, tint: Color, compact: Bool, largeSurface: Bool) {
        self.base = base
        self.tint = tint
        self.compact = compact
        self.largeSurface = largeSurface
    }

    func body(content: Content) -> some View {
        let a = reduced ? 0 : GlassDefaults.unit(amount)
        let e = GlassDefaults.unit(edge)
        let r = radius.isFinite ? min(32, max(4, radius)) : GlassDefaults.radius
        let shape = RoundedRectangle(cornerRadius: CGFloat(compact ? r * 0.55 : r), style: .continuous)
        let blur = a > 0.01 && (quality == "Rich" || (quality == "Balanced" && largeSurface))
        content.background {
            ZStack {
                if blur { shape.fill(.ultraThinMaterial).opacity(a) }
                shape.fill(base.opacity(1 - 0.72 * a))
                if a > 0.01 {
                    shape.fill(LinearGradient(colors: [tint.opacity(a * 0.16), .white.opacity(a * 0.035), .clear],
                                              startPoint: .topLeading, endPoint: .bottomTrailing))
                }
            }.allowsHitTesting(false)
        }
        .overlay {
            shape.strokeBorder(LinearGradient(colors: [
                tint.opacity(0.11 + e * a * 0.55),
                .white.opacity(0.06 + e * a * 0.12),
                Ink.line.opacity(0.9),
                tint.opacity(0.10 + e * a * 0.34)
            ], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            .allowsHitTesting(false)
        }
    }
}

extension View {
    func lifeGlass(base: Color = Ink.panel, tint: Color = .white,
                   compact: Bool = false, largeSurface: Bool = false) -> some View {
        modifier(GlassSurface(base: base, tint: tint, compact: compact, largeSurface: largeSurface))
    }
}

// Retain standard Button semantics: keyboard, accessibility, actions, disabled states.
// Transform only the visual label, never the surrounding layout or hit targets.
struct GlassNavigationStyle: ButtonStyle {
    var selected: Bool
    var tint: Color = Ink.mint
    func makeBody(configuration: Configuration) -> some View {
        GlassNavigationFace(configuration: configuration, selected: selected, tint: tint)
    }
    private struct GlassNavigationFace: View {
        let configuration: ButtonStyleConfiguration
        let selected: Bool
        let tint: Color
        @State private var hovering = false
        @AppStorage("lifex.glass.motion") private var motion = GlassDefaults.motion
        @Environment(\.accessibilityReduceMotion) private var reduced
        @Environment(\.isEnabled) private var enabled
        init(configuration: ButtonStyleConfiguration, selected: Bool, tint: Color) {
            self.configuration = configuration
            self.selected = selected
            self.tint = tint
        }
        var body: some View {
            let m = reduced ? 0 : GlassDefaults.unit(motion)
            configuration.label
                .background {
                    if selected || hovering {
                        Color.clear.lifeGlass(base: Ink.raised, tint: tint, compact: true)
                            .opacity(selected ? 1 : 0.58)
                    }
                }
                .contentShape(Rectangle())
                .scaleEffect(x: configuration.isPressed ? 1 - 0.045 * m : 1,
                             y: configuration.isPressed ? 1 + 0.035 * m : 1)
                .opacity(enabled ? 1 : 0.4)
                .onHover { hovering = $0 }
                .animation(m == 0 ? nil : .spring(response: 0.32, dampingFraction: 0.62), value: configuration.isPressed)
                .animation(m == 0 ? nil : .easeOut(duration: 0.15), value: hovering)
                .animation(m == 0 ? nil : .spring(response: 0.34, dampingFraction: 0.75), value: selected)
        }
    }
}

struct GlassAppearanceSettings: View {
    @AppStorage("lifex.glass.amount") private var amount = GlassDefaults.amount
    @AppStorage("lifex.glass.edge") private var edge = GlassDefaults.edge
    @AppStorage("lifex.glass.radius") private var radius = GlassDefaults.radius
    @AppStorage("lifex.glass.motion") private var motion = GlassDefaults.motion
    @AppStorage("lifex.glass.quality") private var quality = GlassDefaults.quality
    var body: some View {
        Panel("Glass Studio") {
            Text("Live appearance · changes are saved automatically and never modify your records.")
                .foregroundColor(Ink.dim)
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 14) {
                    setting("Glass intensity", value: $amount, range: 0...1, isPercent: true)
                    setting("Edge reflections", value: $edge, range: 0...1, isPercent: true)
                    setting("Corner radius", value: $radius, range: 4...32, isPercent: false)
                    setting("Spring / jiggle", value: $motion, range: 0...1, isPercent: true)
                    Picker("Rendering quality", selection: $quality) {
                        ForEach(["Eco", "Balanced", "Rich"], id: \.self) { Text($0).tag($0) }
                    }.pickerStyle(.menu)
                    Text("Eco uses translucent gradient surfaces only. Balanced adds blur on large surfaces. Rich adds material blur to individual cards and controls; use Eco if scrolling feels slow.")
                        .font(.caption).foregroundColor(Ink.dim)
                    Button("Reset appearance") {
                        amount = GlassDefaults.amount; edge = GlassDefaults.edge
                        radius = GlassDefaults.radius; motion = GlassDefaults.motion; quality = GlassDefaults.quality
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                GlassMotionPreview().frame(width: 240, height: 230)
            }
            Text("System Reduce Motion and Reduce Transparency take priority over these sliders.")
                .font(.caption).foregroundColor(Ink.dim)
        }
    }
    private func setting(_ label: String, value: Binding<Double>, range: ClosedRange<Double>, isPercent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(label); Spacer()
                Text(isPercent ? String(format: "%.0f%%", value.wrappedValue * 100) : String(format: "%.0f pt", value.wrappedValue))
                    .monospacedDigit().foregroundColor(Ink.dim)
            }
            Slider(value: value, in: range, step: isPercent ? 0.01 : 1) { Text(label) }
                .labelsHidden().accessibilityLabel(label)
        }
    }
}

struct GlassMotionPreview: View {
    @AppStorage("lifex.glass.motion") private var motion = GlassDefaults.motion
    @Environment(\.accessibilityReduceMotion) private var reduced
    @GestureState private var drag = CGSize.zero
    @State private var pulse = false
    @State private var pulseTask: Task<Void, Never>? = nil
    var body: some View {
        let m = reduced ? 0 : GlassDefaults.unit(motion)
        let dx = max(-42.0, min(42.0, Double(drag.width) * 0.65))
        let dy = max(-29.0, min(29.0, Double(drag.height) * 0.65))
        let stretch = m * min(1, abs(dx) / 42 + abs(dy) / 29) * 0.12
        VStack(spacing: 8) {
            Text("LIVE MATERIAL PREVIEW").font(.caption2.weight(.semibold)).tracking(1.4).foregroundColor(Ink.dim)
            ZStack {
                GlassBackdrop()
                VStack(spacing: 5) {
                    Image(systemName: "sparkles").font(.title2).foregroundColor(Ink.mint)
                    Text("LIFE X").font(.headline)
                    Text("Drag and release").font(.caption).foregroundColor(Ink.dim)
                }.frame(width: 125, height: 83).lifeGlass(tint: Ink.mint, largeSurface: true)
                .scaleEffect(x: 1 + stretch + (pulse ? m * 0.10 : 0), y: 1 - stretch * 0.55 - (pulse ? m * 0.07 : 0))
                .rotationEffect(.degrees(Double(dx) * m * 0.11))
                .contentShape(Rectangle())
                .offset(x: CGFloat(dx), y: CGFloat(dy))
                .gesture(DragGesture(minimumDistance: 0).updating($drag) { value, state, transaction in
                    state = reduced ? .zero : value.translation
                    transaction.animation = nil
                })
                .animation(m == 0 || drag != .zero ? nil : .spring(response: 0.34, dampingFraction: 0.82 - m * 0.38), value: drag == .zero)
                .animation(m == 0 ? nil : .spring(response: 0.25, dampingFraction: 0.55), value: pulse)
                .accessibilityHidden(true)
            }.frame(height: 156).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            Button("Test spring") {
                pulseTask?.cancel()
                pulse = true
                pulseTask = Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 110_000_000)
                    if !Task.isCancelled { pulse = false }
                }
            }.disabled(m == 0)
        }.onDisappear { pulseTask?.cancel(); pulse = false }
    }
}

struct SquareStyle: ButtonStyle {
    var selected = false
    var color = Ink.mint
    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration, selected: selected, color: color)
    }
    private struct Face: View {
        let configuration: ButtonStyleConfiguration
        let selected: Bool
        let color: Color
        @State private var hover = false
        init(configuration: ButtonStyleConfiguration, selected: Bool, color: Color) {
            self.configuration = configuration; self.selected = selected; self.color = color
        }
        @Environment(\.isEnabled) private var enabled
        @Environment(\.accessibilityReduceMotion) private var reduced
        @AppStorage("lifex.glass.motion") private var motion = GlassDefaults.motion
        func background() -> Color { selected ? color.opacity(0.15) : hover ? Ink.raised : Ink.side }
        var body: some View {
            let m = reduced ? 0 : GlassDefaults.unit(motion)
            configuration.label.font(.system(size: 12, weight: .medium)).padding(.horizontal, 11).padding(.vertical, 8)
                .foregroundColor(selected ? color : Ink.text)
                .lifeGlass(base: selected ? Ink.raised : background(), tint: selected ? color : .white, compact: true)
                .contentShape(Rectangle())
                .scaleEffect(x: configuration.isPressed ? 1 - 0.045 * m : 1 + (hover ? 0.012 * m : 0), y: configuration.isPressed ? 1 + 0.035 * m : 1)
                .animation(m == 0 ? nil : .spring(response: 0.30, dampingFraction: 0.58), value: configuration.isPressed)
                .opacity(enabled ? (configuration.isPressed ? 0.7 : 1) : 0.4)
                .onHover { hover = $0 }.animation(m == 0 ? nil : .easeInOut(duration: 0.18), value: hover)
        }
    }
}
struct Panel<Content: View>: View {
    let title: String
    let content: Content
    init(_ title: String = "", @ViewBuilder content: () -> Content) { self.title = title; self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !title.isEmpty { Text(title).font(.system(size: 16, weight: .semibold)) }
            content
        }.padding(18).frame(maxWidth: .infinity, alignment: .leading).lifeGlass()
    }
}
struct Metric: View {
    let label: String
    let value: String
    var color = Ink.text
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label.uppercased()).font(.system(size: 10, weight: .semibold)).tracking(1.1).foregroundColor(Ink.dim)
            Text(value).font(.system(size: 25, weight: .medium)).monospacedDigit().foregroundColor(color).lineLimit(1).minimumScaleFactor(0.55)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(15).lifeGlass(tint: color)
    }
}
struct Field: View {
    let label: String
    @Binding var text: String
    var hint = ""
    @FocusState private var focused: Bool
    init(label: String, text: Binding<String>, hint: String = "") {
        self.label = label; self._text = text; self.hint = hint
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.caption).foregroundColor(Ink.dim)
            TextField(hint, text: $text).textFieldStyle(.plain).focused($focused).padding(8).lifeGlass(base: Ink.side, tint: focused ? Ink.mint : .white, compact: true).accessibilityLabel(Text(label))
        }
    }
}
struct Segment<T: Hashable>: View {
    let values: [T]
    @Binding var selection: T
    let label: (T) -> String
    var body: some View {
        HStack(spacing: 0) {
            ForEach(values, id: \.self) { value in
                Button(label(value)) { selection = value }
                    .buttonStyle(SquareStyle(selected: selection == value))
                    .accessibilityAddTraits(selection == value ? .isSelected : [])
            }
        }
    }
}
struct DayField: View {
    let label: String
    @Binding var key: String
    var body: some View {
        HStack(spacing: 8) {
            Text(label)
            CalendarInput(key: $key, label: label).frame(width: 112, height: 22)
                .padding(.horizontal, 6).padding(.vertical, 3).lifeGlass(base: Ink.side, compact: true)
        }
    }
}
struct RangeSelection {
    var mode = "Month"
    var month = Day.monthStart(Day.key())
    var start = Day.monthStart(Day.key())
    var end = Day.key()
    func bounds(today: String) -> ClosedRange<String>? {
        let lower = mode == "Month" ? month : start
        let upper = min(mode == "Month" ? Day.monthEnd(month) : end, today)
        return lower <= upper ? lower...upper : nil
    }
}
struct RangeControls: View {
    @Binding var range: RangeSelection
    let today: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Segment(values: ["Month","Date range"], selection: $range.mode) { $0 }
                Spacer()
                if range.mode == "Month" {
                    Button { range.month = Day.offset(range.month, -1, unit: .month) } label: { Image(systemName: "chevron.left") }
                        .accessibilityLabel("Previous month")
                    Text(Day.title(range.month, "MMMM yyyy")).frame(minWidth: 120)
                    Button { range.month = Day.offset(range.month, 1, unit: .month) } label: { Image(systemName: "chevron.right") }
                        .disabled(range.month >= Day.monthStart(today)).accessibilityLabel("Next month")
                }
            }
            if range.mode == "Date range" {
                HStack { DayField(label: "From", key: $range.start); DayField(label: "Through", key: $range.end) }
                if range.bounds(today: today) == nil { Text("Select a start date on or before the end date and today.").foregroundColor(Ink.amber) }
            }
        }
    }
}
struct Track: View {
    let fraction: Double
    var color = Ink.mint
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Ink.line)
                Capsule().fill(color).frame(width: geo.size.width * CGFloat(min(1,max(0,fraction))))
            }
        }.frame(height: 5).accessibilityHidden(true)
    }
}
struct BarItem: Identifiable {
    let name: String
    let value: Int
    let display: String
    var id: String { name }
}
struct Bars: View {
    let items: [BarItem]
    var color = Ink.mint
    var body: some View {
        let peak = max(items.map(\.value).max() ?? 0, 1)
        VStack(spacing: 6) {
            GeometryReader { geo in
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(items) { item in
                        ZStack(alignment: .bottom) {
                            Rectangle().fill(Ink.side)
                            Rectangle().fill(color).frame(height: geo.size.height * CGFloat(item.value) / CGFloat(peak))
                        }.help("\(item.name) · \(item.display)")
                            .accessibilityElement(children: .ignore).accessibilityLabel("\(item.name), \(item.display)")
                    }
                }
            }.frame(height: 72)
            HStack { Text(items.first?.name ?? ""); Spacer(); Text(items.last?.name ?? "") }.font(.caption).foregroundColor(Ink.dim)
        }
    }
}
@MainActor
struct EditorShell<Content: View>: View {
    @EnvironmentObject var vm: WorkspaceModel
    let title: String
    let saveLabel: String
    let scheme: ColorScheme?
    let save: () throws -> Void
    let content: Content
    @State private var error: String?
    init(_ title: String, button: String = "Save", scheme: ColorScheme? = .dark, save: @escaping () throws -> Void, @ViewBuilder content: () -> Content) {
        self.title = title; self.scheme = scheme; saveLabel = button; self.save = save; self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title).font(.title2.weight(.semibold))
            Divider()
            ScrollView { VStack(alignment: .leading, spacing: 14) { content }.padding(2).frame(maxWidth: .infinity, alignment: .leading) }
            if let message = error { Text(message).foregroundColor(Ink.amber).fixedSize(horizontal: false, vertical: true) }
            HStack {
                Spacer()
                Button("Cancel") { vm.editor = nil }.keyboardShortcut(.cancelAction)
                Button(saveLabel) {
                    do { try save(); vm.editor = nil }
                    catch is UserCancelled { }
                    catch { self.error = error.localizedDescription }
                }.buttonStyle(SquareStyle(selected: true)).keyboardShortcut(.defaultAction)
            }
        }.padding(24).frame(width: 530, height: 530).foregroundColor(Ink.text).background(GlassBackdrop())
            .buttonStyle(SquareStyle()).preferredColorScheme(scheme)
    }
}
struct UserCancelled: Error {}
