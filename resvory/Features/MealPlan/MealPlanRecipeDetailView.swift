import ComposableArchitecture
import Foundation
import SwiftData

// MARK: - MealPlanRecipeDetailReducer

@Reducer
struct MealPlanRecipeDetailReducer {
    @ObservableState
    struct State: Equatable {
        var recipe: Recipe
        var dayId: PersistentIdentifier
        var fridgeStock: [PersistentIdentifier: Double] = [:]
        var isCooked: Bool = false
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case fridgeStockLoaded([PersistentIdentifier: Double])
        case cookedStateLoaded(Bool)
        case markAsCookedTapped
        case cookSucceeded
        case cookFailed(String)
    }

    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.dismiss) var dismiss

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                let dayId = state.dayId
                let recipeName = state.recipe.name
                return .run { send in
                    let fridgeItems = try await databaseClient.fetchFridgeItems()
                    var stock: [PersistentIdentifier: Double] = [:]
                    for fi in fridgeItems where !fi.isExpired {
                        guard let ing = fi.ingredient else { continue }
                        stock[ing.persistentModelID, default: 0] += fi.quantity
                    }
                    await send(.fridgeStockLoaded(stock))
                    // Check persisted cooked state on MainActor so SwiftData
                    // relationships are properly faulted in.
                    let plans = try await databaseClient.fetchMealPlans()
                    let isCooked: Bool = await MainActor.run {
                        plans.flatMap(\.days).first(where: { $0.persistentModelID == dayId })?.isRecipeCooked(recipeName) ?? false
                    }
                    await send(.cookedStateLoaded(isCooked))
                }
            case let .fridgeStockLoaded(stock):
                state.fridgeStock = stock
                return .none
            case let .cookedStateLoaded(isCooked):
                if isCooked {
                    state.isCooked = true
                }
                return .none
            case .markAsCookedTapped:
                let recipe = state.recipe
                let dayId = state.dayId
                let recipeName = state.recipe.name
                return .run { send in
                    try await databaseClient.deductFridgeForRecipe(recipe)
                    try await databaseClient.markRecipeCooked(dayId, recipeName)
                    await send(.cookSucceeded)
                }
            case .cookSucceeded:
                state.isCooked = true
                return .none
            case .cookFailed:
                return .none
            }
        }
    }
}


// MARK: - MealPlanRecipeDetailView

import SwiftUI

struct MealPlanRecipeDetailView: View {
    @Bindable var store: StoreOf<MealPlanRecipeDetailReducer>
    @Environment(\.dismiss) private var dismiss
    @State private var showAllSteps = false

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heroHeader
                    statsRow
                    ingredientsSection
                    stepsSection
                }
                .padding(.bottom, 120)
            }

            // Sticky bottom button
            VStack(spacing: 6) {
                if store.isCooked {
                    cookedBanner
                } else {
                    markAsCookedButton
                }
                Text("Fridge ingredients will be reduced by recipe amounts")
                    .font(.custom("Poppins-Regular", size: 11))
                    .foregroundStyle(Color.resvoryGray)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 34)
            .background(
                Color.white
                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: -4)
            )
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
        }
        .onAppear { store.send(.onAppear) }
    }

    // MARK: - Hero Header

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [Color.resvoryOrange, Color.resvoryOrange.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 240)

            if let photoData = store.recipe.photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 240)
                    .clipped()
                    .overlay(
                        LinearGradient(
                            colors: [.clear, Color.resvoryOrange.opacity(0.9)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }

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
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 0) {
            statItem(value: "\(store.recipe.cookTimeMinutes)", label: "minutes", color: Color.resvoryOrange)
            Divider().frame(height: 30)
            statItem(value: "\(store.recipe.ingredients.count)", label: "ingredients", color: Color.resvoryGreen)
            Divider().frame(height: 30)
            statItem(value: "\(store.recipe.servings)", label: "servings", color: Color.resvoryDark)
            Divider().frame(height: 30)
            statItem(value: store.recipe.difficulty, label: "difficulty", color: difficultyColor(store.recipe.difficulty))
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
    }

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

    private func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty.lowercased() {
        case "easy": return Color.resvoryGreen
        case "medium": return Color.resvoryOrange
        case "hard": return Color.resvoryRed
        default: return Color.resvoryDark
        }
    }


    // MARK: - Ingredients Section

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ingredients")
                    .font(.custom("Poppins-SemiBold", size: 18))
                    .foregroundStyle(Color.resvoryDark)
                Text("Items in your fridge will be deducted when cooked")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)
            }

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
                                let ingId = ri.ingredient?.persistentModelID
                                let have = ingId.flatMap { store.fridgeStock[$0] } ?? 0
                                let needed = ri.quantity
                                let status = ingredientStatus(have: have, needed: needed)

                                VStack(spacing: 0) {
                                    HStack(spacing: 8) {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(ri.ingredient?.name ?? "Unknown")
                                                .font(.custom("Poppins-Medium", size: 15))
                                                .foregroundStyle(Color.resvoryDark)
                                            Text(status.subtitle)
                                                .font(.custom("Poppins-Regular", size: 11))
                                                .foregroundStyle(status.color)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing, spacing: 2) {
                                            Text("\(formatQty(needed)) \(ri.unit)")
                                                .font(.custom("Poppins-Medium", size: 14))
                                                .foregroundStyle(Color.resvoryDark)
                                            Text(status.rightLabel)
                                                .font(.custom("Poppins-Regular", size: 11))
                                                .foregroundStyle(status.color)
                                        }
                                        Circle()
                                            .fill(status.color)
                                            .frame(width: 20, height: 20)
                                            .overlay(status.icon)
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
                // Fallback: group by category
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
                                let ingId = ri.ingredient?.persistentModelID
                                let have = ingId.flatMap { store.fridgeStock[$0] } ?? 0
                                let needed = ri.quantity
                                let status = ingredientStatus(have: have, needed: needed)

                                VStack(spacing: 0) {
                                    HStack(spacing: 8) {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(ri.ingredient?.name ?? "Unknown")
                                                .font(.custom("Poppins-Medium", size: 15))
                                                .foregroundStyle(Color.resvoryDark)
                                            Text(status.subtitle)
                                                .font(.custom("Poppins-Regular", size: 11))
                                                .foregroundStyle(status.color)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing, spacing: 2) {
                                            Text("\(formatQty(needed)) \(ri.unit)")
                                                .font(.custom("Poppins-Medium", size: 14))
                                                .foregroundStyle(Color.resvoryDark)
                                            Text(status.rightLabel)
                                                .font(.custom("Poppins-Regular", size: 11))
                                                .foregroundStyle(status.color)
                                        }
                                        Circle()
                                            .fill(status.color)
                                            .frame(width: 20, height: 20)
                                            .overlay(status.icon)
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
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }

    private struct IngredientStatus {
        let subtitle: String
        let rightLabel: String
        let color: Color
        let icon: AnyView
    }

    private func ingredientStatus(have: Double, needed: Double) -> IngredientStatus {
        if have <= 0 {
            return IngredientStatus(
                subtitle: "Not in fridge",
                rightLabel: "0 in fridge",
                color: Color.resvoryRed,
                icon: AnyView(
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                )
            )
        } else if have >= needed {
            return IngredientStatus(
                subtitle: "\(Int(have)) in fridge",
                rightLabel: "Enough",
                color: Color.resvoryGreen,
                icon: AnyView(
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                )
            )
        } else {
            let diff = needed - have
            return IngredientStatus(
                subtitle: "\(Int(have)) in fridge",
                rightLabel: "Need \(Int(diff)) more",
                color: Color.resvoryOrange,
                icon: AnyView(
                    Text("!")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                )
            )
        }
    }


    // MARK: - Steps Section

    private var stepsSection: some View {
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
                    VStack(spacing: 0) {
                        if isLastOverall && (showAllSteps || sortedSteps.count <= 3) {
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
        .padding(.horizontal, 20)
        .padding(.top, 24)
    }

    private func splitInstruction(_ instruction: String) -> (title: String, detail: String?) {
        let separators: [Character] = [".", "\n"]
        if let firstSep = instruction.firstIndex(where: { separators.contains($0) }) {
            let title = String(instruction[instruction.startIndex...firstSep]).trimmingCharacters(in: .whitespacesAndNewlines)
            let rest = String(instruction[instruction.index(after: firstSep)...]).trimmingCharacters(in: .whitespacesAndNewlines)
            return (title, rest.isEmpty ? nil : rest)
        }
        return (instruction, nil)
    }

    // MARK: - Bottom Buttons

    private var markAsCookedButton: some View {
        Button { store.send(.markAsCookedTapped) } label: {
            HStack(spacing: 10) {
                Image(systemName: "checkmark")
                    .font(.system(size: 16, weight: .bold))
                Text("Mark as Cooked")
                    .font(.custom("Poppins-SemiBold", size: 16))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(colors: [Color.resvoryGreen, Color.resvoryGreen.opacity(0.85)], startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private var cookedBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
            Text("Cooked! Fridge updated.")
                .font(.custom("Poppins-SemiBold", size: 16))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.resvoryGray.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
