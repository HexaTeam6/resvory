import SwiftUI

struct ValidationErrorBanner: View {
    let errors: [String]

    var body: some View {
        if !errors.isEmpty {
            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                ForEach(errors, id: \.self) { error in
                    HStack(spacing: DS.Spacing.xs) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundStyle(DS.Colors.danger)
                            .font(.system(size: DS.IconSize.small))
                        Text(error)
                            .font(DS.Typography.small)
                            .foregroundStyle(DS.Colors.danger)
                    }
                }
            }
            .padding(DS.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DS.Colors.danger.opacity(DS.Opacity.subtleTint))
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.smallButton))
        }
    }
}
