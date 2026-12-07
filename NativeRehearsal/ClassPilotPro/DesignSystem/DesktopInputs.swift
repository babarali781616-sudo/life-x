import AppKit
import SwiftUI

/// Keep the native segmented date editor and keyboard handling inside the square field.
struct CalendarInput: NSViewRepresentable {
    @Binding var key: String
    let label: String
    class Coordinator: NSObject {
        var key: Binding<String>
        init(_ key: Binding<String>) { self.key = key }
        @objc func changed(_ sender: NSDatePicker) { key.wrappedValue = Day.key(sender.dateValue) }
    }
    func makeCoordinator() -> Coordinator { Coordinator($key) }
    func makeNSView(context: Context) -> NSDatePicker {
        let picker = NSDatePicker()
        picker.datePickerStyle = .textField
        picker.datePickerMode = .single
        picker.datePickerElements = .yearMonthDay
        picker.isBezeled = false
        picker.isBordered = false
        picker.drawsBackground = false
        picker.calendar = Day.calendar(.current)
        picker.timeZone = .current
        picker.target = context.coordinator
        picker.action = #selector(Coordinator.changed(_:))
        picker.setAccessibilityLabel(label)
        return picker
    }
    func updateNSView(_ picker: NSDatePicker, context: Context) {
        context.coordinator.key = $key
        if let d = Day.date(key), Day.key(picker.dateValue) != key { picker.dateValue = d }
    }
}
struct SquareMenu<T: Hashable>: View {
    let title: String
    let values: [T]
    @Binding var selection: T
    let label: (T) -> String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.caption).foregroundColor(Ink.dim)
            Menu {
                ForEach(values, id: \.self) { value in Button(label(value)) { selection = value } }
            } label: { Text(label(selection)).frame(maxWidth: .infinity, alignment: .leading) }
                .menuStyle(.borderlessButton).padding(8).lifeGlass(base: Ink.side, compact: true).accessibilityLabel(title + ", " + label(selection))
        }
    }
}
