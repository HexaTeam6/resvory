import SwiftUI
import ComposableArchitecture

struct AddSectionSheet: View {
    @Bindable var store: StoreOf<RecipeFormReducer>

    private var isNameEmpty: Bool {
        store.newSectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHandle()

            // Header
            HStack {
                Text("New Section")
                    .font(DS.Typography.sheetTitle)
                    .foregroundStyle(DS.Colors.textPrimary)
                Spacer()
                Button { store.send(.confirmAddSection) } label: {
                    Text("Done")
                        .font(DS.Typography.bodySemiBold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, DS.Spacing.xxl)
                        .padding(.vertical, DS.Spacing.sm)
                        .background(isNameEmpty ? DS.Colors.textSecondary : DS.Colors.primary)
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
                }
                .disabled(isNameEmpty)
            }
            .padding(.horizontal, DS.Spacing.pagePadding)
            .padding(.bottom, DS.Spacing.xxl)

            VStack(alignment: .leading, spacing: DS.Spacing.pagePadding) {
                // Section name input
                FormFieldView("Section Name", required: true) {
                    TextField("e.g. Bumbu Halus", text: Binding(
                        get: { store.newSectionName },
                        set: { store.send(.setNewSectionName($0)) }
                    ))
                    .textFieldStyle(.plain)
                    .foregroundStyle(DS.Colors.textPrimary)
                    .font(DS.Typography.bodyMedium)
                    .inputStyle(isFocused: true)

                    Text("Give your section a descriptive name")
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                }

                // Suggestions
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    Text("Suggestions")
                        .font(DS.Typography.bodySemiBold)
                        .foregroundStyle(DS.Colors.textPrimary)

                    FlowLayout(spacing: DS.Spacing.sm) {
                        ForEach(RecipeFormReducer.State.sectionSuggestions, id: \.self) { suggestion in
                            let isUsed = store.ingredientSections.contains(suggestion)
                            Button {
                                if !isUsed { store.send(.setNewSectionName(suggestion)) }
                            } label: {
                                SuggestionChip(text: suggestion, isUsed: isUsed)
                            }
                            .disabled(isUsed)
                        }
                    }
                }

                // Existing sections
                if !store.ingredientSections.isEmpty {
                    VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                        Text("Existing Sections")
                            .font(DS.Typography.bodySemiBold)
                            .foregroundStyle(DS.Colors.textPrimary)

                        ForEach(store.ingredientSections, id: \.self) { section in
                            ExistingSectionRow(
                                name: section,
                                ingredientCount: store.ingredients.filter { $0.section == section }.count
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, DS.Spacing.pagePadding)

            Spacer()
        }
        .background(DS.Colors.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }
}

// MARK: - Suggestion Chip

struct SuggestionChip: View {
    let text: String
    let isUsed: Bool

    var body: some View {
        HStack(spacing: 5) {
            if isUsed {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
            }
            Text(text)
                .font(DS.Typography.smallMedium)
        }
        .foregroundStyle(isUsed ? DS.Colors.primary : DS.Colors.textSecondary)
        .padding(.horizontal, DS.Spacing.cardPadding)
        .padding(.vertical, DS.Spacing.sm)
        .background(isUsed ? DS.Colors.primaryBackground : DS.Colors.inputBackground)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.modal))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.modal)
                .stroke(isUsed ? DS.Colors.primary.opacity(DS.Opacity.backdrop) : DS.Colors.inputBackground, lineWidth: DS.Border.width)
        )
        .opacity(isUsed ? DS.Opacity.disabled : 1)
    }
}

// MARK: - Existing Section Row

struct ExistingSectionRow: View {
    let name: String
    let ingredientCount: Int

    var body: some View {
        HStack(spacing: DS.Spacing.lg) {
            RoundedRectangle(cornerRadius: 2)
                .fill(DS.Colors.primary)
                .frame(width: 4, height: 20)

            Text(name)
                .font(DS.Typography.bodyMedium)
                .foregroundStyle(DS.Colors.textPrimary)

            Spacer()

            Text("\(ingredientCount) ingredients")
                .font(DS.Typography.caption)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .padding(DS.Spacing.cardPadding)
        .background(DS.Colors.inputBackground.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
    }
}
