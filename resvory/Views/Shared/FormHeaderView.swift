import SwiftUI

/// Reusable form header with back button, title, and trailing action.
///
/// Standard usage with default Save button:
/// ```
/// FormHeaderView(title: "New Recipe", onBack: { ... }, onSave: { ... })
/// ```
///
/// Custom trailing view (e.g. with coachmark):
/// ```
/// FormHeaderView(title: "New Meal Plan", onBack: { ... }) {
///     Button { ... } label: { Text("Save").primaryButtonStyle() }
///         .coachmarkSpotlight(step == 5)
/// }
/// ```
struct FormHeaderView<Trailing: View>: View {
    let title: String
    let onBack: () -> Void
    let trailing: Trailing

    /// Header with a custom trailing view.
    init(
        title: String,
        onBack: @escaping () -> Void,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.onBack = onBack
        self.trailing = trailing()
    }

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: DS.IconSize.large, weight: .semibold))
                    .foregroundStyle(DS.Colors.textPrimary)
                    .frame(width: DS.Size.navButton, height: DS.Size.navButton)
                    .background(DS.Colors.inputBackground)
                    .clipShape(Circle())
            }

            Text(title)
                .font(DS.Typography.pageTitle)
                .foregroundStyle(DS.Colors.textPrimary)
                .padding(.leading, DS.Spacing.lg)

            Spacer()

            trailing
        }
        .padding(.horizontal, DS.Spacing.pagePadding)
        .padding(.top, DS.Spacing.lg)
        .padding(.bottom, DS.Spacing.xl)
    }
}

// Convenience initializer for the common case with a default Save button.
extension FormHeaderView where Trailing == AnyView {
    init(
        title: String,
        onBack: @escaping () -> Void,
        onSave: @escaping () -> Void
    ) {
        self.title = title
        self.onBack = onBack
        self.trailing = AnyView(
            Button(action: onSave) {
                Text("Save")
                    .primaryButtonStyle()
            }
        )
    }
}

/// Reusable list/tab header with title and optional add button.
/// Used on main tab screens (Recipes, Ingredients, Meal Plan, Fridge).
struct TabHeaderView: View {
    let title: String
    var onAdd: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .font(DS.Typography.pageTitle)
                .foregroundStyle(DS.Colors.textPrimary)
            Spacer()
            if let onAdd {
                Button(action: onAdd) {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: DS.Size.navButton, height: DS.Size.navButton)
                        .background(DS.Colors.primary)
                        .clipShape(Circle())
                }
            }
        }
        .padding(.horizontal, DS.Spacing.pagePadding)
        .padding(.top, DS.Spacing.lg)
    }
}
