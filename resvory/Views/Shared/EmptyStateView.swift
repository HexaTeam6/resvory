import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: DS.Spacing.lg) {
            Image(systemName: icon)
                .font(.system(size: DS.IconSize.display))
                .foregroundStyle(DS.Colors.textSecondary.opacity(DS.Opacity.placeholder))
            Text(title)
                .font(DS.Typography.sectionTitle)
                .foregroundStyle(.secondary)
            Text(message)
                .font(DS.Typography.body)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding(DS.Spacing.scrollBottom)
    }
}
