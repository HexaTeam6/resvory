import SwiftUI
import ComposableArchitecture

struct IngredientFormView: View {
    @Bindable var store: StoreOf<IngredientFormReducer>
    @Environment(\.dismiss) private var dismiss

    private let categories = DefaultIngredients.categories
    private let units = ["gram", "kg", "pcs", "ml", "liter", "tbsp", "tsp", "cloves"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ValidationErrorBanner(errors: store.validationErrors)

                // Name
                formField("Ingredient Name *") {
                    TextField("e.g. Chicken Breast", text: $store.name.sending(\.setName))
                        .textFieldStyle(.plain)
                        .foregroundStyle(Color.resvoryDark)
                        .font(.custom("Poppins-Regular", size: 16))
                        .padding(14)
                        .background(Color.resvoryCardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.resvorySearchBg, lineWidth: 1)
                        )
                }

                // Category chips
                formField("Category") {
                    FlowLayout(spacing: 8) {
                        ForEach(categories, id: \.self) { cat in
                            Button {
                                store.send(.setCategory(cat))
                            } label: {
                                Text(cat)
                                    .font(.custom("Poppins-Medium", size: 13))
                                    .foregroundStyle(store.category == cat ? .white : Color.resvoryDark)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(store.category == cat ? Color.resvoryOrange : Color.resvoryCardBackground)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule()
                                            .stroke(store.category == cat ? Color.clear : Color.resvoryGray.opacity(0.3), lineWidth: 1)
                                    )
                            }
                        }
                    }
                }

                // Default Unit chips
                formField("Default Unit *") {
                    FlowLayout(spacing: 8) {
                        ForEach(units, id: \.self) { unit in
                            Button {
                                store.send(.setDefaultUnit(unit))
                            } label: {
                                Text(unit)
                                    .font(.custom("Poppins-Medium", size: 13))
                                    .foregroundStyle(store.defaultUnit == unit ? .white : Color.resvoryDark)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(store.defaultUnit == unit ? Color.resvoryOrange : Color.resvoryCardBackground)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule()
                                            .stroke(store.defaultUnit == unit ? Color.clear : Color.resvoryGray.opacity(0.3), lineWidth: 1)
                                    )
                            }
                        }
                    }
                }

                // Expiry Duration with stepper
                formField("Expiry Duration (days) *") {
                    HStack(spacing: 12) {
                        Button {
                            if store.expiryDurationDays > 1 {
                                store.send(.setExpiryDuration(store.expiryDurationDays - 1))
                            }
                        } label: {
                            Image(systemName: "minus")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.resvoryDark)
                                .frame(width: 44, height: 44)
                                .background(Color.resvorySearchBg)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        IntField(placeholder: "7", value: $store.expiryDurationDays.sending(\.setExpiryDuration))
                            .textFieldStyle(.plain)
                            .foregroundStyle(Color.resvoryDark)
                            .font(.custom("Poppins-Medium", size: 18))
                            .frame(maxWidth: .infinity)
                            .padding(10)
                            .background(Color.resvoryCardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.resvorySearchBg, lineWidth: 1)
                            )

                        Button {
                            store.send(.setExpiryDuration(store.expiryDurationDays + 1))
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.resvoryDark)
                                .frame(width: 44, height: 44)
                                .background(Color.resvorySearchBg)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }

                    Text("How many days this ingredient stays fresh after purchase")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundStyle(Color.resvoryGray)
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .dismissKeyboardOnTap()
        .background(Color.resvoryBackground)
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        .navigationTitle(store.isEditing ? "Edit Ingredient" : "New Ingredient")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.resvoryDark)
                        .frame(width: 36, height: 36)
                        .background(Color.resvorySearchBg)
                        .clipShape(Circle())
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.send(.saveTapped)
                } label: {
                    Text("Save")
                        .font(.custom("Poppins-SemiBold", size: 15))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(Color.resvoryOrange)
                        .clipShape(Capsule())
                }
            }
        }
    }

    private func formField<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.custom("Poppins-SemiBold", size: 14))
                .foregroundStyle(Color.resvoryDark)
            content()
        }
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
