import SwiftUI

struct SheetHandle: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(DS.Colors.textPlaceholder)
            .frame(width: 40, height: 5)
            .padding(.top, DS.Spacing.xl)
            .padding(.bottom, DS.Spacing.xl)
    }
}

struct SheetSearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search..."

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(DS.Colors.textSecondary)
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .foregroundStyle(DS.Colors.textPrimary)
                .font(DS.Typography.body)
        }
        .padding(DS.Spacing.lg)
        .padding(.horizontal, DS.Spacing.xxs)
        .background(DS.Colors.inputBackground)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
    }
}
