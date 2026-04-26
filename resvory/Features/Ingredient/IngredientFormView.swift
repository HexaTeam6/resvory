import SwiftUI
import ComposableArchitecture

struct IngredientFormView: View {
    @Bindable var store: StoreOf<IngredientFormReducer>
    @Environment(\.dismiss) private var dismiss

    private let categories = DefaultIngredients.categories
    private let units = ["gram", "kg", "pcs", "ml", "liter", "tbsp", "tsp", "cloves"]

    var body: some View {
        VStack(spacing: 0) {
            FormHeaderView(
                title: store.isEditing ? "Edit Ingredient" : "New Ingredient",
                onBack: { dismiss() },
                onSave: { store.send(.saveTapped) }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.pagePadding) {
                    ValidationErrorBanner(errors: store.validationErrors)

                    // Name
                    FormFieldView("Ingredient Name", required: true) {
                        TextField("e.g. Chicken Breast", text: $store.name.sending(\.setName))
                            .textFieldStyle(.plain)
                            .foregroundStyle(DS.Colors.textPrimary)
                            .font(DS.Typography.input)
                            .inputStyle()
                    }

                    // Category chips
                    FormFieldView("Category") {
                        FlowLayout(spacing: DS.Spacing.sm) {
                            ForEach(categories, id: \.self) { cat in
                                Button { store.send(.setCategory(cat)) } label: {
                                    Text(cat)
                                        .font(DS.Typography.smallMedium)
                                        .foregroundStyle(store.category == cat ? .white : DS.Colors.textPrimary)
                                        .padding(.horizontal, DS.Spacing.xl)
                                        .padding(.vertical, DS.Spacing.sm)
                                        .background(store.category == cat ? DS.Colors.primary : DS.Colors.card)
                                        .clipShape(Capsule())
                                        .overlay(
                                            Capsule()
                                                .stroke(store.category == cat ? Color.clear : DS.Colors.textSecondary.opacity(DS.Opacity.backdrop), lineWidth: DS.Border.width)
                                        )
                                }
                            }
                        }
                    }

                    // Default Unit chips
                    FormFieldView("Default Unit", required: true) {
                        FlowLayout(spacing: DS.Spacing.sm) {
                            ForEach(units, id: \.self) { unit in
                                Button { store.send(.setDefaultUnit(unit)) } label: {
                                    Text(unit)
                                        .font(DS.Typography.smallMedium)
                                        .foregroundStyle(store.defaultUnit == unit ? .white : DS.Colors.textPrimary)
                                        .padding(.horizontal, DS.Spacing.xl)
                                        .padding(.vertical, DS.Spacing.sm)
                                        .background(store.defaultUnit == unit ? DS.Colors.primary : DS.Colors.card)
                                        .clipShape(Capsule())
                                        .overlay(
                                            Capsule()
                                                .stroke(store.defaultUnit == unit ? Color.clear : DS.Colors.textSecondary.opacity(DS.Opacity.backdrop), lineWidth: DS.Border.width)
                                        )
                                }
                            }
                        }
                    }

                    // Expiry Duration with stepper
                    FormFieldView("Expiry Duration (days)", required: true) {
                        HStack(spacing: DS.Spacing.lg) {
                            Button {
                                if store.expiryDurationDays > 1 {
                                    store.send(.setExpiryDuration(store.expiryDurationDays - 1))
                                }
                            } label: {
                                Image(systemName: "minus")
                                    .font(.system(size: DS.IconSize.small, weight: .semibold))
                                    .foregroundStyle(DS.Colors.textPrimary)
                                    .frame(width: DS.Size.stepper, height: DS.Size.stepper)
                                    .background(DS.Colors.inputBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.smallButton))
                            }

                            IntField(placeholder: "7", value: $store.expiryDurationDays.sending(\.setExpiryDuration))
                                .textFieldStyle(.plain)
                                .foregroundStyle(DS.Colors.textPrimary)
                                .font(DS.Typography.sectionTitle)
                                .frame(maxWidth: .infinity)
                                .inputStyle()

                            Button {
                                store.send(.setExpiryDuration(store.expiryDurationDays + 1))
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: DS.IconSize.small, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: DS.Size.stepper, height: DS.Size.stepper)
                                    .background(DS.Colors.primary)
                                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.smallButton))
                            }
                        }

                        Text("How many days this ingredient stays fresh after purchase")
                            .font(DS.Typography.caption)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                }
                .padding(.horizontal, DS.Spacing.pagePadding)
                .padding(.bottom, DS.Spacing.scrollBottom)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .dismissKeyboardOnTap()
        .background(DS.Colors.background)
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
    }
}

// MARK: - Flow Layout for chips

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: ProposedViewSize(width: bounds.width, height: bounds.height), subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
