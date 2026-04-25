import ComposableArchitecture
import Foundation
import SwiftData

// MARK: - IngredientFormReducer

@Reducer
struct IngredientFormReducer {
    @ObservableState
    struct State: Equatable {
        var name: String = ""
        var category: String = ""
        var defaultUnit: String = ""
        var expiryDurationDays: Int = 7
        var validationErrors: [String] = []
        var isEditing: Bool = false
        var existingIngredientId: PersistentIdentifier?
    }

    enum Action: Equatable, Sendable {
        case setName(String)
        case setCategory(String)
        case setDefaultUnit(String)
        case setExpiryDuration(Int)
        case saveTapped
        case saveSucceeded
        case saveFailed(String)
    }

    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.dismiss) var dismiss

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .setName(name):
                state.name = name
                state.validationErrors.removeAll()
                return .none
            case let .setCategory(category):
                state.category = category
                return .none
            case let .setDefaultUnit(unit):
                state.defaultUnit = unit
                state.validationErrors.removeAll()
                return .none
            case let .setExpiryDuration(days):
                state.expiryDurationDays = days
                state.validationErrors.removeAll()
                return .none

            case .saveTapped:
                var errors: [String] = []
                if state.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errors.append("Nama bahan wajib diisi")
                }
                if state.defaultUnit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errors.append("Satuan default wajib diisi")
                }
                if state.expiryDurationDays <= 0 {
                    errors.append("Durasi kedaluwarsa harus lebih dari 0 hari")
                }
                if !errors.isEmpty {
                    state.validationErrors = errors
                    return .none
                }
                state.validationErrors = []
                let name = state.name.trimmingCharacters(in: .whitespacesAndNewlines)
                let category = state.category
                let unit = state.defaultUnit
                let days = state.expiryDurationDays
                let isEditing = state.isEditing
                let existingId = state.existingIngredientId

                return .run { send in
                    // Check for duplicate name + category
                    let all = try await databaseClient.fetchIngredients()
                    let duplicate = all.first { ing in
                        ing.name.lowercased() == name.lowercased()
                            && ing.category.lowercased() == category.lowercased()
                            && ing.persistentModelID != existingId
                    }
                    if duplicate != nil {
                        await send(.saveFailed("Bahan '\(name)' dengan kategori '\(category)' sudah ada"))
                        return
                    }

                    if isEditing, let existingId {
                        if let existing = all.first(where: { $0.persistentModelID == existingId }) {
                            await MainActor.run {
                                existing.name = name
                                existing.category = category
                                existing.defaultUnit = unit
                                existing.expiryDurationDays = days
                            }
                            try await databaseClient.saveIngredient(existing)
                            // Cascade unit change — non-blocking
                            do {
                                try await databaseClient.updateIngredientUnit(existingId, unit)
                            } catch {
                                // Cascade failed but ingredient is saved
                            }
                        }
                    } else {
                        let ingredient = Ingredient(
                            name: name,
                            category: category,
                            defaultUnit: unit,
                            expiryDurationDays: days
                        )
                        try await databaseClient.saveIngredient(ingredient)
                    }
                    await send(.saveSucceeded)
                } catch: { error, send in
                    await send(.saveFailed(error.localizedDescription))
                }

            case .saveSucceeded:
                return .run { _ in await dismiss() }

            case let .saveFailed(msg):
                state.validationErrors = [msg]
                return .none
            }
        }
    }
}

// MARK: - IngredientReducer

@Reducer
struct IngredientReducer {
    @ObservableState
    struct State: Equatable {
        var ingredients: IdentifiedArrayOf<Ingredient> = []
        var searchText: String = ""
        @Presents var destination: Destination.State?
        var usageWarning: UsageWarning?

        struct UsageWarning: Equatable {
            let ingredient: Ingredient
            let usedByRecipes: [Recipe]
        }

        var filteredIngredients: [Ingredient] {
            let base = ingredients.elements
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return base
            }
            let query = searchText.lowercased()
            return base.filter { $0.name.lowercased().contains(query) }
        }
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case searchTextChanged(String)
        case addIngredientTapped
        case ingredientTapped(Ingredient)
        case deleteIngredient(Ingredient)
        case deleteConfirmed(Ingredient)
        case deleteCancelled
        case deleteSucceeded
        case deleteFailed(String)
        case ingredientsLoaded([Ingredient])
        case usageCheckResult(Ingredient, [Recipe])
        case destination(PresentationAction<Destination.Action>)
    }

    @Reducer(state: .equatable, action: .equatable)
    enum Destination {
        case addEdit(IngredientFormReducer)
    }

    @Dependency(\.databaseClient) var databaseClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let ingredients = try await databaseClient.fetchIngredients()
                    await send(.ingredientsLoaded(ingredients))
                }

            case let .searchTextChanged(text):
                state.searchText = text
                return .none

            case .addIngredientTapped:
                state.destination = .addEdit(IngredientFormReducer.State())
                return .none

            case let .ingredientTapped(ingredient):
                var formState = IngredientFormReducer.State()
                formState.isEditing = true
                formState.existingIngredientId = ingredient.persistentModelID
                formState.name = ingredient.name
                formState.category = ingredient.category
                formState.defaultUnit = ingredient.defaultUnit
                formState.expiryDurationDays = ingredient.expiryDurationDays
                state.destination = .addEdit(formState)
                return .none

            case let .deleteIngredient(ingredient):
                let ing = ingredient
                return .run { send in
                    let recipes = try await databaseClient.ingredientUsedByRecipes(ing)
                    await send(.usageCheckResult(ing, recipes))
                }

            case let .usageCheckResult(ingredient, recipes):
                if recipes.isEmpty {
                    state.usageWarning = nil
                    let ing = ingredient
                    return .run { send in
                        try await databaseClient.deleteIngredient(ing)
                        await send(.deleteSucceeded)
                    } catch: { error, send in
                        await send(.deleteFailed(error.localizedDescription))
                    }
                } else {
                    state.usageWarning = .init(ingredient: ingredient, usedByRecipes: recipes)
                    return .none
                }

            case let .deleteConfirmed(ingredient):
                state.usageWarning = nil
                let ing = ingredient
                return .run { send in
                    try await databaseClient.deleteIngredient(ing)
                    await send(.deleteSucceeded)
                } catch: { error, send in
                    await send(.deleteFailed(error.localizedDescription))
                }

            case .deleteCancelled:
                state.usageWarning = nil
                return .none

            case .deleteSucceeded:
                return .run { send in
                    let ingredients = try await databaseClient.fetchIngredients()
                    await send(.ingredientsLoaded(ingredients))
                }

            case .deleteFailed:
                return .none

            case let .ingredientsLoaded(ingredients):
                state.ingredients = IdentifiedArrayOf(uniqueElements: ingredients)
                return .none

            case .destination(.presented(.addEdit(.saveSucceeded))):
                state.destination = nil
                return .run { send in
                    let ingredients = try await databaseClient.fetchIngredients()
                    await send(.ingredientsLoaded(ingredients))
                }

            case .destination:
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
    }
}
