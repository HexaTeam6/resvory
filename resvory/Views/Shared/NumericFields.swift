import SwiftUI

/// A TextField for Double input that shows a placeholder instead of 0.
struct NumericField: View {
    let placeholder: String
    @Binding var value: Double

    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.decimalPad)
            .focused($isFocused)
            .onChange(of: text) { _, newText in
                let trimmed = newText.replacingOccurrences(of: ",", with: ".")
                if let parsed = Double(trimmed), parsed > 0 {
                    value = parsed
                } else if trimmed.isEmpty {
                    value = 0
                }
            }
            .onChange(of: isFocused) { _, focused in
                if !focused {
                    text = value > 0 ? formatQty(value) : ""
                }
            }
            .onChange(of: value) { _, newValue in
                if !isFocused {
                    text = newValue > 0 ? formatQty(newValue) : ""
                }
            }
            .onAppear {
                text = value > 0 ? formatQty(value) : ""
            }
    }
}

/// A TextField for Int input that shows a placeholder instead of 0.
struct IntField: View {
    let placeholder: String
    @Binding var value: Int

    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.numberPad)
            .focused($isFocused)
            .onChange(of: text) { _, newText in
                let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
                if let parsed = Int(trimmed), parsed > 0 {
                    value = parsed
                } else if trimmed.isEmpty {
                    value = 0
                }
            }
            .onChange(of: isFocused) { _, focused in
                if !focused {
                    text = value > 0 ? "\(value)" : ""
                }
            }
            .onChange(of: value) { _, newValue in
                if !isFocused {
                    text = newValue > 0 ? "\(newValue)" : ""
                }
            }
            .onAppear {
                text = value > 0 ? "\(value)" : ""
            }
    }
}
