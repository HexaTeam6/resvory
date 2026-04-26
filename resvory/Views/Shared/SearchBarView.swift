import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    var placeholder: String = "Search..."

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(DS.Colors.textSecondary)
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .foregroundStyle(DS.Colors.textPrimary)
                .font(DS.Typography.bodyMedium)
        }
        .padding(DS.Spacing.lg)
        .padding(.horizontal, DS.Spacing.xxs)
        .background(DS.Colors.inputBackground)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
    }
}
