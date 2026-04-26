import SwiftUI
import ComposableArchitecture

struct AddFridgeItemView: View {
    @Bindable var store: StoreOf<AddFridgeItemReducer>
    @Environment(\.dismiss) private var dismiss
    @State private var showIngredientPicker = false

    var body: some View {
        VStack(spacing: 0) {
            FormHeaderView(
                title: "Add to Fridge",
                onBack: { dismiss() },
                onSave: { store.send(.saveTapped) }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.pagePadding) {
                    ValidationErrorBanner(errors: store.validationErrors)

                    // Select Ingredient
                    FormFieldView("Select Ingredient", required: true) {
                        Button { showIngredientPicker = true } label: {
                            HStack {
                                Text(store.selectedIngredient?.name ?? "Choose ingredient")
                                    .font(DS.Typography.input)
                                    .foregroundStyle(
                                        store.selectedIngredient != nil
                                        ? DS.Colors.textPrimary
                                        : DS.Colors.textSecondary
                                    )
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.system(size: DS.IconSize.small))
                                    .foregroundStyle(DS.Colors.textSecondary)
                            }
                            .inputStyle()
                        }
                    }

                    // Quantity + Unit
                    FormFieldView("Quantity", required: true) {
                        HStack(spacing: DS.Spacing.lg) {
                            NumericField(placeholder: "0", value: $store.quantity.sending(\.setQuantity))
                                .textFieldStyle(.plain)
                                .foregroundStyle(DS.Colors.textPrimary)
                                .font(DS.Typography.input)
                                .inputStyle()

                            Text(store.selectedIngredient?.defaultUnit ?? "gram")
                                .font(DS.Typography.bodyMedium)
                                .foregroundStyle(DS.Colors.textPrimary)
                                .padding(.horizontal, DS.Spacing.xxl)
                                .padding(.vertical, DS.Spacing.cardPadding)
                                .background(DS.Colors.inputBackground)
                                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
                        }
                    }

                    // Purchase Date
                    FormFieldView("Purchase Date", required: true) {
                        HStack {
                            DatePicker(
                                "",
                                selection: $store.purchaseDate.sending(\.setPurchaseDate),
                                displayedComponents: .date
                            )
                            .labelsHidden()
                            .datePickerStyle(.compact)
                            .font(DS.Typography.input)

                            Spacer()

                            Image(systemName: "calendar")
                                .font(.system(size: DS.IconSize.large))
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                        .inputStyle()
                    }

                    // Auto-calculated Expiry card
                    if let ingredient = store.selectedIngredient {
                        let expiryDate = Calendar.current.date(
                            byAdding: .day,
                            value: ingredient.expiryDurationDays,
                            to: store.purchaseDate
                        ) ?? store.purchaseDate

                        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                            Text("Auto-calculated Expiry")
                                .font(DS.Typography.bodyMedium)
                                .foregroundStyle(DS.Colors.success)

                            HStack {
                                Text("Expires on")
                                    .font(DS.Typography.body)
                                    .foregroundStyle(DS.Colors.textPrimary)
                                Spacer()
                                Text(expiryDate, style: .date)
                                    .font(DS.Typography.bodySemiBold)
                                    .foregroundStyle(DS.Colors.success)
                            }

                            HStack {
                                Text("Shelf life")
                                    .font(DS.Typography.body)
                                    .foregroundStyle(DS.Colors.textPrimary)
                                Spacer()
                                Text("\(ingredient.expiryDurationDays) days (from ingredient data)")
                                    .font(DS.Typography.small)
                                    .foregroundStyle(DS.Colors.textSecondary)
                            }
                        }
                        .padding(DS.Spacing.xl)
                        .background(DS.Colors.success.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: DS.Radius.largeButton)
                                .stroke(DS.Colors.success.opacity(0.15), lineWidth: DS.Border.width)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.largeButton))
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
        .onAppear { store.send(.onAppear) }
        .sheet(isPresented: $showIngredientPicker) {
            ingredientPickerSheet
        }
    }

    // MARK: - Ingredient Picker Sheet

    private var ingredientPickerSheet: some View {
        VStack(spacing: 0) {
            SheetHandle()

            HStack {
                Text("Select Ingredient")
                    .font(AppFont.poppins(.semiBold, size: 20))
                    .foregroundStyle(DS.Colors.textPrimary)
                Spacer()
            }
            .padding(.horizontal, DS.Spacing.pagePadding)
            .padding(.bottom, DS.Spacing.xl)

            SheetSearchBar(
                text: Binding(
                    get: { store.ingredientSearchText },
                    set: { store.send(.ingredientSearchChanged($0)) }
                ),
                placeholder: "Search ingredients..."
            )
            .padding(.horizontal, DS.Spacing.xxl)
            .padding(.bottom, DS.Spacing.lg)

            Divider().padding(.horizontal, DS.Spacing.pagePadding)

            if store.availableIngredients.isEmpty {
                Spacer()
                EmptyStateView(icon: "leaf", title: "No Ingredients", message: "Add ingredients in the Ingredients tab first")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(store.filteredIngredients, id: \.persistentModelID) { ingredient in
                            Button {
                                store.send(.selectIngredient(ingredient))
                                showIngredientPicker = false
                            } label: {
                                IngredientPickerRow(
                                    name: ingredient.name,
                                    subtitle: "\(ingredient.category) · \(ingredient.defaultUnit)",
                                    isSelected: store.selectedIngredient == ingredient,
                                    selectionStyle: .radio
                                )
                            }
                            Divider().padding(.horizontal, DS.Spacing.pagePadding)
                        }
                    }
                }
            }
        }
        .background(DS.Colors.background)
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.hidden)
    }
}
