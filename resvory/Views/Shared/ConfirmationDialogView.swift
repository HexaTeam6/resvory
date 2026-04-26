import SwiftUI

struct ConfirmationDialogView: View {
    let icon: String
    let iconColor: Color
    let title: String
    let message: String
    let confirmLabel: String
    let confirmColor: Color
    let onCancel: () -> Void
    let onConfirm: () -> Void

    init(
        icon: String = "trash",
        iconColor: Color = .resvoryRed,
        title: String,
        message: String,
        confirmLabel: String = "Delete",
        confirmColor: Color = .resvoryRed,
        onCancel: @escaping () -> Void,
        onConfirm: @escaping () -> Void
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
        self.message = message
        self.confirmLabel = confirmLabel
        self.confirmColor = confirmColor
        self.onCancel = onCancel
        self.onConfirm = onConfirm
    }

    var body: some View {
        ZStack {
            Color.black.opacity(DS.Opacity.backdrop)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture { onCancel() }

            VStack(spacing: DS.Spacing.xl) {
                Image(systemName: icon)
                    .font(.system(size: DS.IconSize.dialog))
                    .foregroundStyle(iconColor)
                    .frame(width: DS.Size.dialogIcon, height: DS.Size.dialogIcon)
                    .background(iconColor.opacity(DS.Opacity.subtleTint))
                    .clipShape(Circle())

                VStack(spacing: DS.Spacing.xs) {
                    Text(title)
                        .font(DS.Typography.dialogTitle)
                        .foregroundStyle(DS.Colors.textPrimary)

                    Text(message)
                        .font(DS.Typography.body)
                        .foregroundStyle(DS.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: DS.Spacing.md) {
                    Button(action: onCancel) {
                        Text("Cancel")
                            .font(DS.Typography.dialogButton)
                            .foregroundStyle(DS.Colors.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, DS.Spacing.cardPadding)
                            .background(DS.Colors.inputBackground)
                            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
                    }

                    Button(action: onConfirm) {
                        Text(confirmLabel)
                            .font(DS.Typography.dialogButton)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, DS.Spacing.cardPadding)
                            .background(confirmColor)
                            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
                    }
                }
            }
            .padding(.top, 28)
            .padding(.horizontal, DS.Spacing.pagePadding)
            .padding(.bottom, DS.Spacing.xxl)
            .frame(width: DS.Size.dialogWidth)
            .background(DS.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.modal))
        }
    }
}
