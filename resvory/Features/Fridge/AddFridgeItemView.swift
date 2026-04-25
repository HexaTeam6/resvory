import SwiftUI
import ComposableArchitecture

struct AddFridgeItemView: View {
    @Bindable var store: StoreOf<AddFridgeItemReducer>
    @Environment(\.dismiss) private var dismiss
    @State private var showIngredientPicker = false

    var body: some View {
        VStack(spacing: 0) {
            // Custom header
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.resvoryDark)
                        .frame(width: 40, height: 40)
                        .background(Color.resvorySearchBg)
                        .clipShape(Circle())
                }
                Text("Add to Fridge")
                    .font(.custom("Playfair Display", size: 26).weight(.bold))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
                Button { store.send(.saveTapped) } label: {
                    Text("Save")
                        .font(.custom("Poppins-SemiBold", size: 15))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.resvoryOrange)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 16)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    ValidationErrorBanner(errors: store.validationErrors)

                    // Select Ingredient
                    formField("Select Ingredient", required: true) {
                        Button { showIngredientPicker = true } label: {
                            HStack {
                                Text(store.selectedIngredient?.name ?? "Choose ingredient")
                                    .font(.custom("Poppins-Regular", size: 16))
                                    .foregroundStyle(
                                        store.selectedIngredient != nil
                                        ? Color.resvoryDark
                                        : Color.resvoryGray
                                    )
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Color.resvoryGray)
                            }
                            .padding(14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.resvorySearchBg, lineWidth: 1.5)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Quantity + Unit
                    formField("Quantity", required: true) {
                        HStack(spacing: 12) {
                            NumericField(placeholder: "0", value: $store.quantity.sending(\.setQuantity))
                                .textFieldStyle(.plain)
                                .foregroundStyle(Color.resvoryDark)
                                .font(.custom("Poppins-Regular", size: 16))
                                .padding(14)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.resvorySearchBg, lineWidth: 1.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            Text(store.selectedIngredient?.defaultUnit ?? "gram")
                                .font(.custom("Poppins-Medium", size: 15))
                                .foregroundStyle(Color.resvoryDark)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 14)
                                .background(Color.resvorySearchBg)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Purchase Date
                    formField("Purchase Date", required: true) {
                        HStack {
                            DatePicker(
                                "",
                                selection: $store.purchaseDate.sending(\.setPurchaseDate),
                                displayedComponents: .date
                            )
                            .labelsHidden()
                            .datePickerStyle(.compact)
                            .font(.custom("Poppins-Regular", size: 16))

                            Spacer()

                            Image(systemName: "calendar")
                                .font(.system(size: 18))
                                .foregroundStyle(Color.resvoryGray)
                        }
                        .padding(14)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.resvorySearchBg, lineWidth: 1.5)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Auto-calculated Expiry card
                    if let ingredient = store.selectedIngredient {
                        let expiryDate = Calendar.current.date(
                            byAdding: .day,
                            value: ingredient.expiryDurationDays,
                            to: store.purchaseDate
                        ) ?? store.purchaseDate

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Auto-calculated Expiry")
                                .font(.custom("Poppins-SemiBold", size: 15))
                                .foregroundStyle(Color.resvoryGreen)

                            HStack {
                                Text("Expires on")
                                    .font(.custom("Poppins-Regular", size: 14))
                                    .foregroundStyle(Color.resvoryDark)
                                Spacer()
                                Text(expiryDate, style: .date)
                                    .font(.custom("Poppins-SemiBold", size: 14))
                                    .foregroundStyle(Color.resvoryGreen)
                            }

                            HStack {
                                Text("Shelf life")
                                    .font(.custom("Poppins-Regular", size: 14))
                                    .foregroundStyle(Color.resvoryDark)
                                Spacer()
                                Text("\(ingredient.expiryDurationDays) days (from ingredient data)")
                                    .font(.custom("Poppins-Regular", size: 13))
                                    .foregroundStyle(Color.resvoryGray)
                            }
                        }
                        .padding(16)
                        .background(Color.resvoryGreen.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.resvoryGreen.opacity(0.15), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .dismissKeyboardOnTap()
        .background(Color.resvoryBackground)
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
            // Handle
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(red: 209/255, green: 209/255, blue: 214/255))
                .frame(width: 40, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 16)

            // Header
            HStack {
                Text("Select Ingredient")
                    .font(AppFont.poppins(.semiBold, size: 20))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)

            // Search
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color.resvoryGray)

                TextField("Search ingredients...", text: Binding(
                    get: { store.ingredientSearchText },
                    set: { store.send(.ingredientSearchChanged($0)) }
                ))
                .textFieldStyle(.plain)
                .foregroundStyle(Color.resvoryDark)
                .font(.custom("Poppins-Regular", size: 14))
            }
            .padding(12)
            .padding(.horizontal, 4)
            .background(Color.resvorySearchBg)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 20)
            .padding(.bottom, 12)

            Divider().padding(.horizontal, 24)

            if store.availableIngredients.isEmpty {
                Spacer()
                EmptyStateView(
                    icon: "leaf",
                    title: "No Ingredients",
                    message: "Add ingredients in the Ingredients tab first"
                )
                Spacer()
            } else {
                // Ingredient list
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(store.filteredIngredients, id: \.persistentModelID) { ingredient in
                            Button {
                                store.send(.selectIngredient(ingredient))
                                showIngredientPicker = false
                            } label: {
                                HStack(spacing: 12) {
                                    // Radio button
                                    let isSelected = store.selectedIngredient == ingredient
                                    ZStack {
                                        if isSelected {
                                            Circle()
                                                .fill(Color.resvoryOrange)
                                                .frame(width: 24, height: 24)
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundStyle(.white)
                                        } else {
                                            Circle()
                                                .stroke(Color(red: 209/255, green: 209/255, blue: 214/255), lineWidth: 2)
                                                .frame(width: 24, height: 24)
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ingredient.name)
                                            .font(.custom("Poppins-Medium", size: 15))
                                            .foregroundStyle(Color.resvoryDark)
                                        Text("\(ingredient.category) · \(ingredient.defaultUnit)")
                                            .font(.custom("Poppins-Regular", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                    }

                                    Spacer()
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 24)
                            }

                            Divider()
                                .padding(.horizontal, 24)
                        }
                    }
                }
            }
        }
        .background(Color.resvoryBackground)
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Form Field

    private func formField<Content: View>(
        _ label: String,
        required: Bool = false,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text(label)
                    .font(.custom("Poppins-Medium", size: 14))
                    .foregroundStyle(Color.resvoryDark)
                if required {
                    Text("*")
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundStyle(Color.resvoryOrange)
                }
            }
            content()
        }
    }
}
