import ComposableArchitecture
import Foundation
import SwiftData

@Reducer
struct RecipeReducer {
    @ObservableState
    struct State: Equatable {
        var recipes: IdentifiedArrayOf<Recipe> = []
        var searchText: String = ""
        var filterTab: RecipeFilterTab = .all
        var recommendations: [RecommendationReducer.RecipeRecommendation] = []
        @Presents var destination: Destination.State?

        enum RecipeFilterTab: Equatable, Sendable {
            case all, recommended
        }

        var filteredRecipes: [Recipe] {
            let base = recipes.elements
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return base
            }
            let query = searchText.lowercased()
            return base.filter { $0.name.lowercased().contains(query) }
        }

        var filteredRecommendations: [RecommendationReducer.RecipeRecommendation] {
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return recommendations
            }
            let query = searchText.lowercased()
            return recommendations.filter { $0.recipe.name.lowercased().contains(query) }
        }
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case searchTextChanged(String)
        case filterTabChanged(State.RecipeFilterTab)
        case addRecipeTapped
        case recipeTapped(Recipe)
        case recipesLoaded([Recipe])
        case recommendationsLoaded([Recipe], [FridgeItem])
        case loadFailed(String)
        case destination(PresentationAction<Destination.Action>)
    }

    @Reducer(state: .equatable, action: .equatable)
    enum Destination {
        case detail(RecipeDetailReducer)
        case addEdit(RecipeFormReducer)
    }

    @Dependency(\.databaseClient) var databaseClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let recipes = try await databaseClient.fetchRecipes()
                    await send(.recipesLoaded(recipes))
                    let fridgeItems = try await databaseClient.fetchFridgeItems()
                    await send(.recommendationsLoaded(recipes, fridgeItems))
                } catch: { error, send in
                    await send(.loadFailed(error.localizedDescription))
                }

            case let .searchTextChanged(text):
                state.searchText = text
                return .none

            case let .filterTabChanged(tab):
                state.filterTab = tab
                return .none

            case .addRecipeTapped:
                state.destination = .addEdit(RecipeFormReducer.State())
                return .none

            case let .recipeTapped(recipe):
                state.destination = .detail(RecipeDetailReducer.State(recipe: recipe))
                return .none

            case let .recipesLoaded(recipes):
                state.recipes = IdentifiedArrayOf(uniqueElements: recipes)
                return .none

            case let .recommendationsLoaded(recipes, fridgeItems):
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

                    return RecommendationReducer.RecipeRecommendation(
                        recipe: recipe,
                        matchPercentage: percentage,
                        availableIngredients: available,
                        missingIngredients: missing
                    )
                }
                .sorted { $0.matchPercentage > $1.matchPercentage }
                return .none

            case .loadFailed:
                return .none

            case .destination(.presented(.detail(.delegate(.recipeDeleted)))):
                // Grab the recipe before dismissing
                let recipe: Recipe?
                if case let .detail(detailState) = state.destination {
                    recipe = detailState.recipe
                } else {
                    recipe = nil
                }
                state.destination = nil
                return .run { [recipe, databaseClient] send in
                    // Wait for dismiss animation to complete before deleting
                    try await Task.sleep(for: .milliseconds(600))
                    if let recipe {
                        try? await databaseClient.deleteRecipe(recipe)
                    }
                    let recipes = try await databaseClient.fetchRecipes()
                    await send(.recipesLoaded(recipes))
                }

            case .destination(.presented(.detail(.delegate(.recipeUpdated)))):
                return .run { send in
                    let recipes = try await databaseClient.fetchRecipes()
                    await send(.recipesLoaded(recipes))
                }

            case .destination(.presented(.detail(.delegate(let delegate)))):
                switch delegate {
                case .shareRecipe:
                    return .none
                case .recipeDeleted:
                    return .none
                case .recipeUpdated:
                    return .none
                }

            case .destination(.presented(.addEdit(.saveSucceeded))):
                state.destination = nil
                return .run { send in
                    let recipes = try await databaseClient.fetchRecipes()
                    await send(.recipesLoaded(recipes))
                }

            case .destination:
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
    }
}
