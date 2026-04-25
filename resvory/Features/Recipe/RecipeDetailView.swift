import SwiftUI
import ComposableArchitecture

struct RecipeDetailView: View {
    @Bindable var store: StoreOf<RecipeDetailReducer>
    @Environment(\.dismiss) private var dismiss
    @State private var showAllSteps = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero header with gradient
                ZStack(alignment: .bottomLeading) {
                    // Gradient background
                    LinearGradient(
                        colors: [Color.resvoryOrange, Color.resvoryOrange.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 280)

                    // Recipe image overlay if exists
                    if let photoData = store.recipe.photoData, let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 280)
                            .clipped()
                            .overlay(
                                LinearGradient(
                                    colors: [.clear, Color.resvoryOrange.opacity(0.9)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }

                    // Title overlay
                    VStack(alignment: .leading, spacing: 4) {
                        Text(store.recipe.name)
                            .font(.custom("Poppins-Bold", size: 26))
                            .foregroundStyle(.white)
                        if !store.recipe.recipeDescription.isEmpty {
                            Text(store.recipe.recipeDescription)
                                .font(.custom("Poppins-Regular", size: 14))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }

                // Stats row
                HStack(spacing: 0) {
                    statItem(value: "\(store.recipe.cookTimeMinutes)", label: "minutes", color: Color.resvoryOrange)
                    Divider().frame(height: 30)
                    statItem(value: "\(store.recipe.ingredients.count)", label: "ingredients", color: Color.resvoryDark)
                    Divider().frame(height: 30)
                    statItem(value: "\(store.recipe.servings)", label: "servings", color: Color.resvoryDark)
                    Divider().frame(height: 30)
                    statItem(value: store.recipe.difficulty, label: "difficulty", color: difficultyStatColor(store.recipe.difficulty))
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 8)

                // Content
                VStack(alignment: .leading, spacing: 24) {
                    // Ingredients section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ingredients")
                            .font(.custom("Poppins-SemiBold", size: 18))
                            .foregroundStyle(Color.resvoryDark)

                        // Check if any ingredients have sections
                        let hasSections = store.recipe.ingredients.contains { !(($0.section ?? "").isEmpty) }

                        if hasSections {
                            // Group by section
                            let grouped = Dictionary(grouping: store.recipe.ingredients) { ri in
                                (ri.section ?? "").isEmpty ? "Other" : ri.section!
                            }
                            let seenSections = orderedSections(from: store.recipe.ingredients)

                            ForEach(seenSections, id: \.self) { section in
                                if let items = grouped[section] {
                                    VStack(alignment: .leading, spacing: 0) {
                                        Text(section)
                                            .font(.custom("Poppins-Medium", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                            .padding(.top, 8)
                                            .padding(.bottom, 4)

                                        ForEach(Array(items.enumerated()), id: \.element.persistentModelID) { index, ri in
                                            VStack(spacing: 0) {
                                                HStack {
                                                    Text(ri.ingredient?.name ?? "Unknown")
                                                        .font(.custom("Poppins-Regular", size: 14))
                                                        .foregroundStyle(Color.resvoryDark)
                                                    Spacer()
                                                    Text("\(formatQty(ri.quantity)) \(ri.unit)")
                                                        .font(.custom("Poppins-Regular", size: 14))
                                                        .foregroundStyle(Color.resvoryGray)
                                                }
                                                .padding(.vertical, 12)

                                                if index < items.count - 1 {
                                                    Divider()
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            // Fallback: group by category (backward compatible)
                            let grouped = Dictionary(grouping: store.recipe.ingredients) { ri in
                                ri.ingredient?.category ?? ""
                            }
                            let sortedCategories = grouped.keys.sorted {
                                ingredientCategorySortIndex($0) < ingredientCategorySortIndex($1)
                            }

                            ForEach(sortedCategories, id: \.self) { category in
                                if let items = grouped[category] {
                                    VStack(alignment: .leading, spacing: 0) {
                                        Text(category.isEmpty ? "Other" : category)
                                            .font(.custom("Poppins-Medium", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                            .padding(.top, 8)
                                            .padding(.bottom, 4)

                                        ForEach(Array(items.enumerated()), id: \.element.persistentModelID) { index, ri in
                                            VStack(spacing: 0) {
                                                HStack {
                                                    Text(ri.ingredient?.name ?? "Unknown")
                                                        .font(.custom("Poppins-Regular", size: 14))
                                                        .foregroundStyle(Color.resvoryDark)
                                                    Spacer()
                                                    Text("\(formatQty(ri.quantity)) \(ri.unit)")
                                                        .font(.custom("Poppins-Regular", size: 14))
                                                        .foregroundStyle(Color.resvoryGray)
                                                }
                                                .padding(.vertical, 12)

                                                if index < items.count - 1 {
                                                    Divider()
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Steps section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Cooking Steps")
                            .font(.custom("Poppins-SemiBold", size: 18))
                            .foregroundStyle(Color.resvoryDark)

                        let sortedSteps = store.recipe.steps.sorted { $0.orderIndex < $1.orderIndex }
                        let visibleSteps = showAllSteps ? sortedSteps : Array(sortedSteps.prefix(3))
                        ForEach(Array(visibleSteps.enumerated()), id: \.offset) { index, step in
                            let isLastVisible = index == visibleSteps.count - 1
                            let isLastOverall = index == sortedSteps.count - 1
                            HStack(alignment: .top, spacing: 14) {
                                // Step number column with connecting line
                                VStack(spacing: 0) {
                                    if isLastOverall && (showAllSteps || sortedSteps.count <= 3) {
                                        // Green checkmark for last step
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(.white)
                                            .frame(width: 28, height: 28)
                                            .background(Color.resvoryGreen)
                                            .clipShape(Circle())
                                    } else {
                                        Text("\(index + 1)")
                                            .font(.custom("Poppins-Bold", size: 13))
                                            .foregroundStyle(.white)
                                            .frame(width: 28, height: 28)
                                            .background(Color.resvoryOrange)
                                            .clipShape(Circle())

                                        // Connecting line
                                        if !isLastVisible {
                                            Rectangle()
                                                .fill(Color.resvoryOrange.opacity(0.3))
                                                .frame(width: 2)
                                        }
                                    }
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    let parts = splitInstruction(step.instruction)
                                    Text(parts.title)
                                        .font(.custom("Poppins-Medium", size: 14))
                                        .foregroundStyle(Color.resvoryDark)
                                    if let detail = parts.detail {
                                        Text(detail)
                                            .font(.custom("Poppins-Regular", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                    }
                                }
                            }
                        }

                        if sortedSteps.count > 3 {
                            Button {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    showAllSteps.toggle()
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(showAllSteps ? "Show Less" : "Show More (\(sortedSteps.count - 3) more)")
                                        .font(.custom("Poppins-SemiBold", size: 14))
                                    Image(systemName: showAllSteps ? "chevron.up" : "chevron.down")
                                        .font(.system(size: 12, weight: .semibold))
                                }
                                .foregroundStyle(Color.resvoryOrange)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.resvoryOrange.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }

                    // Share button
                    PrimaryButton("Share Recipe", icon: "square.and.arrow.up") {
                        store.send(.shareTapped)
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
        .background(Color.resvoryBackground)
        .ignoresSafeArea(edges: .top)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.25))
                        .clipShape(Circle())
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 8) {
                    Button { store.send(.editTapped) } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(.white.opacity(0.25))
                            .clipShape(Circle())
                    }
                    Button { store.send(.deleteTapped) } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(.white.opacity(0.25))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .overlay {
            if store.showDeleteConfirmation {
                deleteConfirmationModal
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: store.showDeleteConfirmation)
        .navigationDestination(
            item: $store.scope(state: \.destination?.editForm, action: \.destination.editForm)
        ) { formStore in
            RecipeFormView(store: formStore)
        }
        .sheet(
            item: $store.scope(state: \.destination?.share, action: \.destination.share)
        ) { shareStore in
            RecipeShareView(store: shareStore)
        }
    }

    // MARK: - Helpers

    private func statItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.custom("Poppins-Bold", size: 18))
                .foregroundStyle(color)
            Text(label)
                .font(.custom("Poppins-Regular", size: 11))
                .foregroundStyle(Color.resvoryGray)
        }
        .frame(maxWidth: .infinity)
    }

    private func difficultyStatColor(_ difficulty: String) -> Color {
        switch difficulty.lowercased() {
        case "easy": return Color.resvoryGreen
        case "medium": return Color.resvoryOrange
        case "hard": return Color.resvoryRed
        default: return Color.resvoryDark
        }
    }

    private func splitInstruction(_ instruction: String) -> (title: String, detail: String?) {
        // Split on first period or newline to create title/detail
        let separators: [Character] = [".", "\n"]
        if let firstSep = instruction.firstIndex(where: { separators.contains($0) }) {
            let title = String(instruction[instruction.startIndex...firstSep]).trimmingCharacters(in: .whitespacesAndNewlines)
            let rest = String(instruction[instruction.index(after: firstSep)...]).trimmingCharacters(in: .whitespacesAndNewlines)
            return (title, rest.isEmpty ? nil : rest)
        }
        return (instruction, nil)
    }

    // MARK: - Delete Confirmation Modal

    private var deleteConfirmationModal: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture { store.send(.deleteCancelled) }

            VStack(spacing: 16) {
                // Trash icon
                Image(systemName: "trash")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.resvoryRed)
                    .frame(width: 56, height: 56)
                    .background(Color.resvoryRed.opacity(0.08))
                    .clipShape(Circle())

                // Text
                VStack(spacing: 6) {
                    Text("Delete Recipe?")
                        .font(.custom("Poppins-Bold", size: 18))
                        .foregroundStyle(Color.resvoryDark)

                    Text("Are you sure you want to delete \"\(store.recipe.name)\"? This action cannot be undone.")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundStyle(Color.resvoryGray)
                        .multilineTextAlignment(.center)
                }

                // Buttons
                HStack(spacing: 10) {
                    Button { store.send(.deleteCancelled) } label: {
                        Text("Cancel")
                            .font(.custom("Poppins-SemiBold", size: 15))
                            .foregroundStyle(Color.resvoryDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.resvorySearchBg)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button { store.send(.deleteConfirmed) } label: {
                        Text("Delete")
                            .font(.custom("Poppins-SemiBold", size: 15))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.resvoryRed)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding(.top, 28)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
            .frame(width: 300)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
}
