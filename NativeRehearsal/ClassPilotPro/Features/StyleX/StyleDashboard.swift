import SwiftUI
import AppKit
import UniformTypeIdentifiers

enum StyleAppearance: String, CaseIterable {
    case system = "System", light = "Light", dark = "Dark"
    static let key = "lifex.stylex.appearance"
    var scheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

@MainActor
final class StyleProfileSession: ObservableObject {
    @Published private(set) var snapshot: StyleSnapshot?
    @Published private(set) var error: String?

    func reload() {
        do {
            snapshot = try StyleProfileFile(root: StagePaths.root()).load()
            error = nil
        } catch {
            snapshot = nil
            self.error = error.localizedDescription
        }
    }

    func save(_ profile: StyleProfile, replacing revision: UUID?, restoring: Bool = false) throws {
        do {
            snapshot = try StyleProfileFile(root: StagePaths.root()).save(profile, replacing: revision, restoring: restoring)
            error = nil
        } catch {
            reload()
            throw error
        }
    }
}

@MainActor
struct StyleDashboard: View {
    @EnvironmentObject private var vm: WorkspaceModel
    @EnvironmentObject private var session: StyleProfileSession
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let current = session.snapshot {
                StyleProfileOverview(profile: current.profile, month: Int(vm.today.dropFirst(5).prefix(2)) ?? 0,
                                     edit: { vm.editor = .style(current, restored: nil) },
                                     export: { Self.export(current, vm: vm) }, restore: { Self.reviewBackup(current, vm: vm) })
            } else if let error = session.error {
                Panel("Profile could not open") {
                    Text(error)
                    Button("Retry", action: session.reload)
                }
            } else {
                ProgressView("Opening profile…")
            }
        }.onAppear(perform: session.reload)
    }

    static func export(_ current: StyleSnapshot, vm: WorkspaceModel) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "STYLE X Profile.json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let stage = try StagePaths.root().deletingLastPathComponent().resolvingSymlinksInPath()
            let target = url.resolvingSymlinksInPath().standardizedFileURL
            guard !target.path.hasPrefix(stage.path + "/") else {
                throw StyleProfileIssue("Choose a backup destination outside the managed rehearsal folder.")
            }
            try StyleProfileFile.encode(current).write(to: target, options: .atomic)
            vm.toast("STYLE X profile exported")
        } catch { vm.showError(error) }
    }

    static func reviewBackup(_ current: StyleSnapshot, vm: WorkspaceModel) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let restored = try StyleProfileFile.decode(StyleProfileFile.readDocument(at: url))
            vm.editor = .style(current, restored: restored.profile)
        } catch { vm.showError(error) }
    }
}

@MainActor
private struct StyleProfileOverview: View {
    let profile: StyleProfile
    let month: Int
    let edit: () -> Void
    let export: () -> Void
    let restore: () -> Void
    @State private var showAppearance = false
    @AppStorage(StyleAppearance.key) private var appearance = StyleAppearance.system
    @AppStorage("lifex.glass.amount") private var glass = GlassDefaults.amount

    init(profile: StyleProfile, month: Int, edit: @escaping () -> Void,
         export: @escaping () -> Void, restore: @escaping () -> Void) {
        self.profile = profile
        self.month = month
        self.edit = edit
        self.export = export
        self.restore = restore
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], alignment: .leading, spacing: 12) {
                fact("Body shape", profile.fitShape, icon: "figure.stand")
                fact("Current complexion", profile.complexion, icon: "sun.max")
                fact("Current season", profile.hemisphere.season(month: month), icon: "leaf")
                    .help("Meteorological season for the \(profile.hemisphere.rawValue.lowercased()) hemisphere")
            }
            Panel("Wardrobe preferences") {
                detail("Preferred styles", profile.styles.joined(separator: " · "))
                Divider()
                detail("Occasions", profile.occasions.joined(separator: " · "))
                Divider()
                detail("Budget per item", profile.budget)
            }
            Panel("Personal details") {
                detail("Age and gender", [profile[.age].map { "\(Int($0)) years" } ?? "", profile.gender]
                    .filter { !$0.isEmpty }.joined(separator: " · "))
                if let cm = profile[.height] {
                    let inches = Int((cm / 2.54).rounded())
                    detail("Height", "≈ \(inches / 12)′ \(inches % 12)″ · \(number(cm)) cm")
                } else { detail("Height", "") }
                detail("Weight", profile[.weight].map { number($0) + " kg" } ?? "")
                detail("Fitness goal", profile[.goal].map { number($0) + " kg" } ?? "")
                detail("Face shape", profile.faceShape.isEmpty ? "" : profile.faceShape + (profile.reassessFace ? " · subject to reassessment" : ""))
                detail("Natural skin tone", profile.skinTone, empty: "Not yet determined")
                detail("Skin undertone", profile.undertone, empty: "Not yet determined")
            }
        }
    }

    private var header: some View {
        let p = profile
        let completion = p.completion
        let fraction = Double(completion.filled) / Double(completion.total)
        return VStack(alignment: .leading, spacing: 18) {
            HStack {
                Label("Personal style profile", systemImage: "person.crop.square")
                    .font(.headline).foregroundColor(Ink.dim)
                Spacer()
                Button { showAppearance.toggle() } label: { Image(systemName: "slider.horizontal.3") }
                    .accessibilityLabel("STYLE X appearance").help("STYLE X appearance")
                    .popover(isPresented: $showAppearance) { appearanceControls }
                Menu {
                    Button("Export profile backup…", action: export)
                    Button("Restore profile backup…", action: restore)
                } label: { Image(systemName: "archivebox") }
                .accessibilityLabel("Profile backups").help("Profile backups").fixedSize()
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(p.name.isEmpty ? "Your profile" : p.name)
                    .font(.system(size: 38, weight: .medium, design: .serif))
                    .accessibilityAddTraits(.isHeader)
                let byline = [p.occupation, p.location].filter { !$0.isEmpty }.joined(separator: "  ·  ")
                if !byline.isEmpty { Text(byline).foregroundColor(Ink.dim) }
            }
            HStack(alignment: .bottom, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Profile completion").font(.subheadline.weight(.semibold))
                    Text("\(completion.filled) of \(completion.total) fields · \(Int((fraction * 100).rounded()))%")
                        .font(.caption).monospacedDigit().foregroundColor(Ink.dim)
                    Track(fraction: fraction)
                }.frame(maxWidth: 270, alignment: .leading)
                Spacer(minLength: 4)
                Button(action: edit) { Label("Edit profile", systemImage: "pencil") }
                    .buttonStyle(SquareStyle(selected: true))
            }
        }.padding(22).lifeGlass(base: Ink.panel, tint: Ink.mint, largeSurface: true)
    }

    private var appearanceControls: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("STYLE X appearance").font(.headline)
            Picker("Theme", selection: $appearance) {
                ForEach(StyleAppearance.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)
            HStack {
                Text("LIFE X glass intensity")
                Spacer()
                Text("\(Int((GlassDefaults.unit(glass) * 100).rounded()))%").monospacedDigit()
            }
            Slider(value: $glass, in: 0...1, step: 0.01) { Text("LIFE X glass intensity") }
                .labelsHidden()
        }.padding(18).frame(width: 290)
    }

    private func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...3)))
    }

    private func fact(_ label: String, _ value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(label, systemImage: icon).font(.caption.weight(.medium)).foregroundColor(Ink.dim)
            Text(value.isEmpty ? "Not set" : value).font(.title3.weight(.semibold))
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading).lifeGlass()
    }

    private func detail(_ label: String, _ value: String, empty: String = "Not set") -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Text(label).foregroundColor(Ink.dim).fixedSize()
                Spacer(minLength: 8)
                Text(value.isEmpty ? empty : value).fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.caption).foregroundColor(Ink.dim)
                Text(value.isEmpty ? empty : value)
            }
        }
    }
}

#if DEBUG
@MainActor
struct StyleDashboard_Previews: PreviewProvider {
    static var previews: some View {
        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
            ScrollView {
                StyleProfileOverview(profile: StyleProfile(), month: 12, edit: {}, export: {}, restore: {})
                    .padding(24)
            }
            .frame(width: 740, height: 750)
            .foregroundColor(Ink.text)
            .background(GlassBackdrop())
            .buttonStyle(SquareStyle())
            .preferredColorScheme(scheme)
            .previewDisplayName(scheme == .light ? "STYLE X · Light" : "STYLE X · Dark")
        }
    }
}
#endif
