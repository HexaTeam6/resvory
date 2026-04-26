import SwiftUI

struct SectionHeaderView: View {
    let title: String
    var action: (() -> Void)?
    var actionLabel: String?

    var body: some View {
        HStack {
            Text(title)
                .font(DS.Typography.label)
                .foregroundStyle(DS.Colors.textPrimary)
            Spacer()
            if let action, let actionLabel {
                Button(action: action) {
                    HStack(spacing: DS.Spacing.xxs) {
                        Image(systemName: "plus")
                        Text(actionLabel)
                    }
                    .font(DS.Typography.body)
                    .foregroundStyle(DS.Colors.primary)
                }
            }
        }
    }
}
