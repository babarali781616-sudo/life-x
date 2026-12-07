import SwiftUI

@MainActor
struct StyleProfileEditor: View {
    private enum Section: String, CaseIterable { case identity = "Identity", features = "Appearance", size = "Measurements", choices = "Preferences" }
    @EnvironmentObject private var session: StyleProfileSession
    @EnvironmentObject private var vm: WorkspaceModel
    @AppStorage(StyleAppearance.key) private var appearance = StyleAppearance.system
    @State private var section = Section.identity
    @State private var draft: StyleProfileDraft
    let original: StyleSnapshot
    private let isRestoring: Bool

    init(original: StyleSnapshot, restored: StyleProfile?) {
        self.original = original
        isRestoring = restored != nil
        _draft = State(initialValue: StyleProfileDraft(restored ?? original.profile))
    }

    var body: some View {
        EditorShell(isRestoring ? "Review profile backup" : "Edit style profile",
                    button: isRestoring ? "Restore profile" : "Save profile", scheme: appearance.scheme, save: save) {
            Picker("Profile section", selection: $section) {
                ForEach(Section.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented).labelsHidden()
            switch section {
            case .identity:
                Field(label: "Name", text: $draft.profile.name)
                Field(label: "Gender", text: $draft.profile.gender)
                Field(label: "Occupation", text: $draft.profile.occupation)
                Field(label: "Location", text: $draft.profile.location)
                Picker("Hemisphere for seasons", selection: $draft.profile.hemisphere) {
                    ForEach(StyleHemisphere.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                numberFields(StyleQuantity.basics)
            case .features:
                Field(label: "Body shape", text: $draft.profile.bodyShape)
                Field(label: "Face shape", text: $draft.profile.faceShape)
                Toggle("Face shape is subject to reassessment", isOn: $draft.profile.reassessFace)
                Field(label: "Current complexion", text: $draft.profile.complexion)
                Field(label: "Natural skin tone", text: $draft.profile.skinTone, hint: "Not yet determined")
                Field(label: "Skin undertone", text: $draft.profile.undertone, hint: "Not yet determined")
            case .size:
                Text("Optional measurements in centimetres. These don’t affect profile completion.")
                    .font(.callout).foregroundColor(Ink.dim)
                numberFields(StyleQuantity.measurements)
            case .choices:
                choiceGrid("Preferred clothing styles", choices: StyleProfile.fashionChoices, selected: $draft.profile.styles)
                Divider()
                choiceGrid("Occasions", choices: StyleProfile.occasionChoices, selected: $draft.profile.occasions)
                Divider()
                Picker("Clothing budget per item (PKR)", selection: $draft.profile.budget) {
                    Text("Not set").tag("")
                    ForEach(StyleProfile.budgets, id: \.self) { Text($0).tag($0) }
                }
            }
        }
    }

    private func numberFields(_ quantities: [StyleQuantity]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 195), spacing: 14)], alignment: .leading, spacing: 14) {
            ForEach(quantities, id: \.self) { key in
                Field(label: key.label, text: Binding(get: { draft.numbers[key, default: ""] },
                                                      set: { draft.numbers[key] = $0 }), hint: "Not set")
            }
        }
    }

    private func choiceGrid(_ title: String, choices: [String], selected: Binding<[String]>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 145))], alignment: .leading, spacing: 8) {
                ForEach(choices, id: \.self) { choice in
                    Toggle(choice, isOn: Binding(get: { selected.wrappedValue.contains(choice) }, set: { checked in
                        var values = Set(selected.wrappedValue)
                        if checked { values.insert(choice) } else { values.remove(choice) }
                        selected.wrappedValue = choices.filter(values.contains)
                    })).toggleStyle(.checkbox).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private func save() throws {
        var edited = try draft.resolved()
        if !isRestoring && edited.bodyShape != original.profile.bodyShape { edited.automaticShape = false }
        try session.save(edited, replacing: original.revision, restoring: isRestoring)
        vm.toast(isRestoring ? "STYLE X profile restored" : "STYLE X profile saved")
    }
}
