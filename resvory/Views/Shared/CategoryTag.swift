import SwiftUI

struct CategoryTag: View {
    let text: String
    let color: Color
    let backgroundColor: Color

    var body: some View {
        Text(text)
            .font(DS.Typography.tiny)
            .foregroundStyle(color)
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, 3)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))
    }
}
