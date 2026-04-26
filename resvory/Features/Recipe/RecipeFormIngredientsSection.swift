import SwiftUI
import ComposableArchitecture

// MARK: - Ingredients Section

struct RecipeFormIngredientsSection: View {
    @Bindable var store: StoreOf<RecipeFormReducer>

    private var hasError: Bool { store.fieldErrors["ingredients"] != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            // Header
            HStack {
                HStack(spacing: DS.Spacing.xxs) {
                    Text("Ingredients")
                        .font(DS.Typography.label)
                        .foregroundStyle(hasError ? DS.Colors.danger : DS.Colors.textPrimary)
                    Text("*")
                        .font(DS.Typography.label)
                        .foregroundStyle(hasError ? DS.Colors.danger : DS.Colors.primary)
                }
                Spacer()

                if !store.ingredientSections.isEmpty {
                    Button { store.send(.addSectionTapped) } label: {
                        HStack(spacing: DS.Spacing.xxs) {
                            Image(systemName: "plus")
                                .font(.system(size: 10, weight: .bold))
                            Text("Add Section")
                                .font(DS.Typography.smallSemiBold)
                        }
                        .secondaryPillStyle()
                    }
                }
            }

            Text("Group ingredients into sections (e.g. Bumbu Basah, Bumbu Kering)")
                .font(DS.Typography.caption)
                .foregroundStyle(DS.Colors.textSecondary)

            if store.ingredientSections.isEmpty {
                ForEach(store.ingredients) { row in
                    RecipeIngredientRowView(row: row, store: store)
                }
                DashedPlaceholderRow(icon: "plus.circle.fill", text: "Select ingredient...") {
                    store.send(.openIngredientPicker)
                }
                AddNewSectionButton { store.send(.addSectionTapped) }
            } else {
                ForEach(store.ingredientSections, id: \.self) { section in
                    IngredientSectionView(section: section, store: store)
                }
                AddNewSectionButton { store.send(.addSectionTapped) }
            }

            if let error = store.fieldErrors["ingredients"] {
                InlineErrorView(message: error)
            }
        }
        .sheet(isPresented: Binding(
            get: { store.showAddSectionSheet },
            set: { if !$0 { store.send(.dismissAddSection) } }
        )) {
            AddSectionSheet(store: store)
        }
    }
}

// MARK: - Ingredient Section View

struct IngredientSectionView: View {
    let section: String
    @Bindable var store: StoreOf<RecipeFormReducer>

    var body: some View {
        let sectionIngredients = store.ingredients.filter { $0.section == section }
        let isCollapsed = store.collapsedSections.contains(section)

        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack(spacing: DS.Spacing.sm) {
                Button {
                    withAnimation(.easeInOut(duration: DS.Animation.fastDuration)) {
                        _ = store.send(.toggleSectionCollapse(section))
                    }
                } label: {
                    Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                        .font(.system(size: DS.IconSize.tiny, weight: .medium))
                        .foregroundStyle(DS.Colors.textSecondary)
                }

                Text(section)
                    .sectionTagStyle()

                Text("\(sectionIngredients.count) items")
                    .font(DS.Typography.caption)
                    .foregroundStyle(DS.Colors.textSecondary)

                Spacer()

                Button { store.send(.deleteSectionTapped(section)) } label: {
                    Image(systemName: "trash")
                        .font(.system(size: DS.IconSize.small))
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            }

            if !isCollapsed {
                ForEach(sectionIngredients) { row in
                    RecipeIngredientRowView(row: row, store: store)
                }
                DashedPlaceholderRow(icon: "plus.circle.fill", text: "Select ingredient...") {
                    store.send(.openIngredientPickerForSection(section))
                }
            }
        }
    }
}

// MARK: - Recipe Ingredient Row View

struct RecipeIngredientRowView: View {
    let row: RecipeIngredientRow
    @Bindable var store: StoreOf<RecipeFormReducer>

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            Text(row.name.isEmpty ? "Ingredient" : row.name)
                .font(DS.Typography.body)
                .foregroundStyle(row.name.isEmpty ? DS.Colors.textSecondary : DS.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            NumericField(placeholder: "0", value: Binding(
                get: { row.quantity },
                set: { store.send(.updateIngredientRow(id: row.id, .setQuantity($0))) }
            ))
            .textFieldStyle(.plain)
            .font(DS.Typography.bodySemiBold)
            .foregroundStyle(DS.Colors.primary)
            .frame(width: 60)
            .multilineTextAlignment(.center)
            .padding(DS.Spacing.sm)
            .background(DS.Colors.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))

            Text(row.unit.isEmpty ? "g" : row.unit)
                .font(DS.Typography.body)
                .foregroundStyle(DS.Colors.textPrimary)
                .frame(width: 50)
                .multilineTextAlignment(.center)
                .padding(DS.Spacing.sm)
                .background(DS.Colors.inputBackground)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))

            Button { store.send(.removeIngredientRow(id: row.id)) } label: {
                Image(systemName: "xmark")
                    .font(.system(size: DS.IconSize.tiny))
                    .foregroundStyle(DS.Colors.textSecondary)
            }
        }
        .padding(.horizontal, DS.Spacing.xl)
        .padding(.vertical, DS.Spacing.xl)
        .cardStyle()
    }
}

// MARK: - Add New Section Button

struct AddNewSectionButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "plus.rectangle")
                    .font(.system(size: DS.IconSize.small, weight: .semibold))
                Text("Add New Section")
                    .font(DS.Typography.bodySemiBold)
            }
            .foregroundStyle(DS.Colors.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DS.Spacing.cardPadding)
            .background(DS.Colors.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.card)
                    .stroke(style: StrokeStyle(lineWidth: DS.Border.inputWidth, dash: DS.Border.dashPatternLarge))
                    .foregroundStyle(DS.Colors.primary.opacity(DS.Opacity.backdrop))
            )
        }
    }
}
