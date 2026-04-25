import ComposableArchitecture
import Foundation
import SwiftData

@Reducer
struct RecommendationReducer {
    @ObservableState
    struct State: Equatable {
        var recommendations: [RecipeRecommendation] = []
        var searchText: String = ""

        var filteredRecommendations: [RecipeRecommendation] {
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return recommendations
            }
            let query = searchText.lowercased()
            return recommendations.filter { $0.recipe.name.lowercased().contains(query) }
        }

        var fullMatchRecipes: [RecipeRecommendation] {
            filteredRecommendations.filter { $0.matchPercentage == 1.0 }
        }
        var partialMatchRecipes: [RecipeRecommendation] {
            filteredRecommendations
                .filter { $0.matchPercentage > 0 && $0.matchPercentage < 1.0 }
                .sorted { $0.matchPercentage > $1.matchPercentage }
        }
    }

    struct RecipeRecommendation: Equatable, Identifiable {
        var id: PersistentIdentifier { recipe.persistentModelID }
        let recipe: Recipe
        let matchPercentage: Double
        let availableIngredients: [Ingredient]
        let missingIngredients: [Ingredient]
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case searchTextChanged(String)
        case dataLoaded([Recipe], [FridgeItem])
    }

    @Dependency(\.databaseClient) var databaseClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let recipes = try await databaseClient.fetchRecipes()
                    let fridgeItems = try await databaseClient.fetchFridgeItems()
                    await send(.dataLoaded(recipes, fridgeItems))
                }

            case let .searchTextChanged(text):
                state.searchText = text
                return .none

            case let .dataLoaded(recipes, fridgeItems):
                let nonExpired = fridgeItems.filter { !$0.isExpired }
                let fridgeIngredientNames = Set(nonExpired.compactMap { $0.ingredient?.name.lowercased() })

                state.recommendations = recipes.compactMap { recipe in
                    let totalIngredients = recipe.ingredients.count
                    guard totalIngredients > 0 else { return nil }

                    var available: [Ingredient] = []
                    var missing: [Ingredient] = []

                    for ri in recipe.ingredients {
                        guard let ingredient = ri.ingredient else { continue }
                        if fridgeIngredientNames.contains(ingredient.name.lowercased()) {
                            available.append(ingredient)
                        } else {
                            missing.append(ingredient)
                        }
                    }

                    let percentage = Double(available.count) / Double(totalIngredients)
                    guard percentage > 0 else { return nil }

                    return RecipeRecommendation(
                        recipe: recipe,
                        matchPercentage: percentage,
                        availableIngredients: available,
                        missingIngredients: missing
                    )
                }
                .sorted { $0.matchPercentage > $1.matchPercentage }

                return .none
            }
        }
    }
}
