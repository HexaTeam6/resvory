import SwiftUI
import ComposableArchitecture

struct IngredientPickerSheet: View {
    @Bindable var store: StoreOf<RecipeFormReducer>

    var body: some View {
        VStack(spacing: 0) {
            SheetHandle()

            HStack {
                Text("Select Ingredients")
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

            // Create New Ingredient
            Button { store.send(.createNewIngredientTapped) } label: {
                HStack(spacing: DS.Spacing.lg) {
                    Image(systemName: "plus")
                        .font(.system(size: DS.IconSize.tiny, weight: .bold))
                        .foregroundStyle(DS.Colors.primary)
                        .frame(width: DS.Size.smallIcon, height: DS.Size.smallIcon)
                        .background(DS.Colors.primary.opacity(DS.Opacity.subtleTint))
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))

                    VStack(alignment: .leading, spacing: 1) {
                        Text("Create New Ingredient")
                            .font(DS.Typography.bodySemiBold)
                            .foregroundStyle(DS.Colors.primary)
                        Text("Add an ingredient not in the list")
                            .font(DS.Typography.tiny)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, DS.Spacing.pagePadding)
                .padding(.vertical, DS.Spacing.lg)
            }

            Divider().padding(.horizontal, DS.Spacing.pagePadding)

            if store.availableIngredients.isEmpty {
                Spacer()
                EmptyStateView(icon: "leaf", title: "No Ingredients", message: "Add ingredients in the Ingredients tab first")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(store.filteredAvailableIngredients, id: \.persistentModelID) { ingredient in
                            Button { store.send(.toggleIngredientSelection(ingredient)) } label: {
                                IngredientPickerRow(
                                    name: ingredient.name,
                                    subtitle: "\(ingredient.category) · \(ingredient.defaultUnit)",
                                    isSelected: store.selectedIngredientIds.contains(ingredient.name),
                                    selectionStyle: .checkbox
                                )
                            }
                            Divider().padding(.horizontal, DS.Spacing.pagePadding)
                        }
                    }
                }
            }

            // Bottom action
            VStack(spacing: DS.Spacing.lg) {
                Divider()
                Text("\(store.selectedIngredientIds.count) ingredients selected")
                    .font(DS.Typography.smallMedium)
                    .foregroundStyle(DS.Colors.textSecondary)

                Button { store.send(.confirmIngredientSelection) } label: {
                    Text("Add Selected")
                        .font(DS.Typography.label)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DS.Spacing.xl)
                        .background(DS.Colors.primary)
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.largeButton))
                }
                .padding(.horizontal, DS.Spacing.xxl)
            }
            .padding(.bottom, DS.Spacing.xxl)
        }
        .background(DS.Colors.background)
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.hidden)
        .sheet(
            item: $store.scope(state: \.createIngredientForm, action: \.createIngredientForm)
        ) { formStore in
            NavigationStack {
                IngredientFormView(store: formStore)
            }
        }
    }
}

// MARK: - Ingredient Picker Row

enum IngredientSelectionStyle {
    case checkbox
    case radio
}

struct IngredientPickerRow: View {
    let name: String
    let subtitle: String
    let isSelected: Bool
    var selectionStyle: IngredientSelectionStyle = .checkbox

    var body: some View {
        HStack(spacing: DS.Spacing.lg) {
            ZStack {
                if isSelected {
                    Group {
                        switch selectionStyle {
                        case .checkbox:
                            RoundedRectangle(cornerRadius: 6)
                                .fill(DS.Colors.primary)
                                .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
                        case .radio:
                            Circle()
                                .fill(DS.Colors.primary)
                                .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
                        }
                    }
                    Image(systemName: "checkmark")
                        .font(.system(size: DS.IconSize.tiny, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    Group {
                        switch selectionStyle {
                        case .checkbox:
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(DS.Colors.textPlaceholder, lineWidth: 2)
                                .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
                        case .radio:
                            Circle()
                                .stroke(DS.Colors.textPlaceholder, lineWidth: 2)
                                .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(DS.Typography.bodyMedium)
                    .foregroundStyle(DS.Colors.textPrimary)
                Text(subtitle)
                    .font(DS.Typography.caption)
                    .foregroundStyle(DS.Colors.textSecondary)
            }

            Spacer()
        }
        .padding(.vertical, DS.Spacing.cardPadding)
        .padding(.horizontal, DS.Spacing.pagePadding)
    }
}
