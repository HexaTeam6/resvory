import SwiftUI

struct DashedPlaceholderRow: View {
    let icon: String
    let text: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(DS.Colors.primary.opacity(DS.Opacity.placeholder))
            Text(text)
                .font(.custom("Poppins-Italic", size: 14))
                .foregroundStyle(DS.Colors.primary.opacity(DS.Opacity.placeholder))
            Spacer()
        }
        .padding(DS.Spacing.lg)
        .background(DS.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.card)
                .stroke(style: StrokeStyle(lineWidth: DS.Border.width, dash: DS.Border.dashPattern))
                .foregroundStyle(DS.Colors.primary.opacity(DS.Opacity.dashedBorder))
        )
        .onTapGesture { action() }
    }
}
