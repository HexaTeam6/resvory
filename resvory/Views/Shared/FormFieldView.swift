import SwiftUI

struct FormFieldView<Content: View>: View {
    let label: String
    let required: Bool
    let hasError: Bool
    let errorMessage: String?
    let content: Content

    init(
        _ label: String,
        required: Bool = false,
        hasError: Bool = false,
        errorMessage: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.label = label
        self.required = required
        self.hasError = hasError
        self.errorMessage = errorMessage
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack(spacing: DS.Spacing.xxs) {
                Text(label)
                    .font(DS.Typography.label)
                    .foregroundStyle(hasError ? DS.Colors.danger : DS.Colors.textPrimary)
                if required {
                    Text("*")
                        .font(DS.Typography.label)
                        .foregroundStyle(hasError ? DS.Colors.danger : DS.Colors.primary)
                }
            }
            content
            if let errorMessage {
                InlineErrorView(message: errorMessage)
            }
        }
    }
}

struct InlineErrorView: View {
    let message: String

    var body: some View {
        HStack(spacing: DS.Spacing.xs) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: DS.IconSize.tiny))
                .foregroundStyle(DS.Colors.danger)
            Text(message)
                .font(DS.Typography.caption)
                .foregroundStyle(DS.Colors.danger)
        }
    }
}
