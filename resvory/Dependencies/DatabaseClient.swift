import Foundation
import SwiftData
import ComposableArchitecture

struct DatabaseClient {
    // Recipe
    var fetchRecipes: @Sendable () async throws -> [Recipe]
    var fetchRecipeById: @Sendable (PersistentIdentifier) async throws -> Recipe?
    var saveRecipe: @Sendable (Recipe) async throws -> Void
    var updateRecipe: @Sendable (Recipe) async throws -> Void
    var deleteRecipe: @Sendable (Recipe) async throws -> Void
    var deleteRecipeIngredients: @Sendable (Recipe) async throws -> Void
    var deleteRecipeSteps: @Sendable (Recipe) async throws -> Void

    // Ingredient
    var fetchIngredients: @Sendable () async throws -> [Ingredient]
    var saveIngredient: @Sendable (Ingredient) async throws -> Void
    var deleteIngredient: @Sendable (Ingredient) async throws -> Void
    var ingredientUsedByRecipes: @Sendable (Ingredient) async throws -> [Recipe]
    var updateIngredientUnit: @Sendable (PersistentIdentifier, String) async throws -> Void

    // MealPlan
    var fetchMealPlans: @Sendable () async throws -> [MealPlan]
    var saveMealPlan: @Sendable (MealPlan) async throws -> Void
    var updateMealPlan: @Sendable (MealPlan) async throws -> Void
    var deleteMealPlan: @Sendable (MealPlan) async throws -> Void
    var markRecipeCooked: @Sendable (PersistentIdentifier, String) async throws -> Void

    // FridgeItem
    var fetchFridgeItems: @Sendable () async throws -> [FridgeItem]
    var saveFridgeItem: @Sendable (FridgeItem) async throws -> Void
    var updateFridgeItem: @Sendable (FridgeItem) async throws -> Void
    var deleteFridgeItem: @Sendable (FridgeItem) async throws -> Void
    var deductFridgeForRecipe: @Sendable (Recipe) async throws -> Void

    // GroceryItem
    var fetchGroceryItems: @Sendable (MealPlan) async throws -> [GroceryItem]
    var saveGroceryItem: @Sendable (GroceryItem) async throws -> Void
    var updateGroceryItem: @Sendable (GroceryItem) async throws -> Void
    var generateGroceryList: @Sendable (MealPlan) async throws -> [GroceryItem]
    var deleteGroceryItems: @Sendable (MealPlan) async throws -> Void
    var fetchInFridgeIngredients: @Sendable (MealPlan) async throws -> [(ingredient: Ingredient, needed: Double, have: Double, unit: String)]

    // Seeding
    var seedDefaultIngredients: @Sendable () async throws -> Void
}

// MARK: - Shared ModelContainer

enum DatabaseClientContainer {
    @MainActor
    static var shared: ModelContainer = {
        let schema = Schema([
            Recipe.self, Ingredient.self, RecipeIngredient.self, RecipeStep.self,
            MealPlan.self, MealPlanDay.self, FridgeItem.self, GroceryItem.self,
        ])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}

// MARK: - Live Implementation

extension DatabaseClient: DependencyKey {
    @MainActor
    static let liveValue: DatabaseClient = {
        let context = DatabaseClientContainer.shared.mainContext

        return DatabaseClient(
            fetchRecipes: { @MainActor in
                let descriptor = FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
                return try context.fetch(descriptor)
            },
            fetchRecipeById: { @MainActor id in
                let descriptor = FetchDescriptor<Recipe>()
                let all = try context.fetch(descriptor)
                return all.first { $0.persistentModelID == id }
            },
            saveRecipe: { @MainActor recipe in
                // Ensure referenced Ingredient objects are managed
                for ri in recipe.ingredients {
                    if let ing = ri.ingredient, ing.modelContext == nil {
                        context.insert(ing)
                    }
                }
                context.insert(recipe)
                try context.save()
            },
            updateRecipe: { @MainActor recipe in
                // Insert unmanaged ingredients first, then unmanaged relationship objects
                for ri in recipe.ingredients {
                    if let ing = ri.ingredient, ing.modelContext == nil {
                        context.insert(ing)
                    }
                    if ri.modelContext == nil {
                        context.insert(ri)
                    }
                }
                for step in recipe.steps {
                    if step.modelContext == nil {
                        context.insert(step)
                    }
                }
                try context.save()
            },
            deleteRecipe: { @MainActor recipe in
                context.delete(recipe)
                try context.save()
            },
            deleteRecipeIngredients: { @MainActor recipe in
                for ri in recipe.ingredients {
                    context.delete(ri)
                }
                recipe.ingredients.removeAll()
            },
            deleteRecipeSteps: { @MainActor recipe in
                for step in recipe.steps {
                    context.delete(step)
                }
                recipe.steps.removeAll()
            },
            fetchIngredients: { @MainActor in
                let descriptor = FetchDescriptor<Ingredient>(sortBy: [SortDescriptor(\.name)])
                return try context.fetch(descriptor)
            },
            saveIngredient: { @MainActor ingredient in
                if ingredient.modelContext == nil {
                    context.insert(ingredient)
                }
                try context.save()
            },
            deleteIngredient: { @MainActor ingredient in
                context.delete(ingredient)
                try context.save()
            },
            ingredientUsedByRecipes: { @MainActor ingredient in
                let allRecipes = try context.fetch(FetchDescriptor<Recipe>())
                return allRecipes.filter { recipe in
                    recipe.ingredients.contains { $0.ingredient?.persistentModelID == ingredient.persistentModelID }
                }
            },
            updateIngredientUnit: { @MainActor ingredientId, newUnit in
                // Find the ingredient name first (no relationship traversal)
                let ingDesc = FetchDescriptor<Ingredient>()
                let ingredients = try context.fetch(ingDesc)
                guard let target = ingredients.first(where: { $0.persistentModelID == ingredientId }) else { return }
                let ingredientName = target.name

                // Now fetch all RecipeIngredients and match by checking
                // the ingredient's name through the relationship
                let riDesc = FetchDescriptor<RecipeIngredient>()
                let allRI = try context.fetch(riDesc)
                for ri in allRI {
                    // Compare by object identity — same managed object
                    if ri.ingredient === target {
                        ri.unit = newUnit
                    }
                }
                if context.hasChanges {
                    try context.save()
                }
            },
            fetchMealPlans: { @MainActor in
                let descriptor = FetchDescriptor<MealPlan>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
                return try context.fetch(descriptor)
            },
            saveMealPlan: { @MainActor plan in
                context.insert(plan)
                try context.save()
            },
            updateMealPlan: { @MainActor plan in
                try context.save()
            },
            deleteMealPlan: { @MainActor plan in
                context.delete(plan)
                try context.save()
            },
            markRecipeCooked: { @MainActor dayId, recipeName in
                let descriptor = FetchDescriptor<MealPlanDay>()
                let allDays = try context.fetch(descriptor)
                if let day = allDays.first(where: { $0.persistentModelID == dayId }) {
                    day.markCooked(recipeName)
                    try context.save()
                }
            },
            fetchFridgeItems: { @MainActor in
                let descriptor = FetchDescriptor<FridgeItem>(sortBy: [SortDescriptor(\.expiryDate)])
                return try context.fetch(descriptor)
            },
            saveFridgeItem: { @MainActor item in
                // If same ingredient + same expiry date exists, sum quantities
                let existingItems = try context.fetch(FetchDescriptor<FridgeItem>())
                if let ing = item.ingredient,
                   let existing = existingItems.first(where: { fi in
                       fi.ingredient?.persistentModelID == ing.persistentModelID
                       && Calendar.current.isDate(fi.expiryDate, inSameDayAs: item.expiryDate)
                   }) {
                    existing.quantity += item.quantity
                } else {
                    context.insert(item)
                }
                try context.save()
            },
            updateFridgeItem: { @MainActor item in
                try context.save()
            },
            deleteFridgeItem: { @MainActor item in
                context.delete(item)
                try context.save()
            },
            deductFridgeForRecipe: { @MainActor recipe in
                let fridgeItems = try context.fetch(FetchDescriptor<FridgeItem>())
                for ri in recipe.ingredients {
                    guard let ing = ri.ingredient else { continue }
                    var remaining = ri.quantity
                    // Find matching fridge items (non-expired first, sorted by expiry)
                    let matching = fridgeItems
                        .filter { $0.ingredient?.persistentModelID == ing.persistentModelID && !$0.isExpired }
                        .sorted { $0.expiryDate < $1.expiryDate }
                    for fi in matching {
                        guard remaining > 0 else { break }
                        if fi.quantity <= remaining {
                            remaining -= fi.quantity
                            context.delete(fi)
                        } else {
                            fi.quantity -= remaining
                            remaining = 0
                        }
                    }
                }
                try context.save()
            },
            fetchGroceryItems: { @MainActor plan in
                let all = try context.fetch(FetchDescriptor<GroceryItem>())
                return all.filter { $0.mealPlan?.persistentModelID == plan.persistentModelID }
            },
            saveGroceryItem: { @MainActor item in
                context.insert(item)
                try context.save()
            },
            updateGroceryItem: { @MainActor item in
                try context.save()
            },
            generateGroceryList: { @MainActor plan in
                // Aggregate all ingredients from meal plan recipes, accounting for servings
                var aggregated: [PersistentIdentifier: (ingredient: Ingredient, quantity: Double, unit: String)] = [:]
                for day in plan.days {
                    for recipe in day.recipes {
                        let mealPlanServings = day.recipeServings[recipe.persistentModelID] ?? recipe.servings
                        let baseServings = max(recipe.servings, 1)
                        let multiplier = Double(mealPlanServings) / Double(baseServings)
                        for ri in recipe.ingredients {
                            guard let ing = ri.ingredient else { continue }
                            let id = ing.persistentModelID
                            if var existing = aggregated[id] {
                                existing.quantity += ri.quantity * multiplier
                                aggregated[id] = existing
                            } else {
                                aggregated[id] = (ingredient: ing, quantity: ri.quantity * multiplier, unit: ri.unit)
                            }
                        }
                    }
                }
                // Subtract non-expired fridge stock
                let fridgeItems = try context.fetch(FetchDescriptor<FridgeItem>())
                var fridgeStock: [PersistentIdentifier: Double] = [:]
                for fi in fridgeItems where !fi.isExpired {
                    guard let ing = fi.ingredient else { continue }
                    fridgeStock[ing.persistentModelID, default: 0] += fi.quantity
                }
                // Delete old grocery items for this plan
                let existingItems = try context.fetch(FetchDescriptor<GroceryItem>())
                for item in existingItems where item.mealPlan?.persistentModelID == plan.persistentModelID {
                    context.delete(item)
                }
                // Create new grocery items
                var result: [GroceryItem] = []
                for (id, entry) in aggregated {
                    let needed = entry.quantity - (fridgeStock[id] ?? 0)
                    guard needed > 0 else { continue }
                    let item = GroceryItem(ingredient: entry.ingredient, totalQuantity: needed, neededQuantity: entry.quantity, unit: entry.unit, mealPlan: plan)
                    context.insert(item)
                    result.append(item)
                }
                try context.save()
                return result
            },
            deleteGroceryItems: { @MainActor plan in
                let all = try context.fetch(FetchDescriptor<GroceryItem>())
                for item in all where item.mealPlan?.persistentModelID == plan.persistentModelID {
                    context.delete(item)
                }
                try context.save()
            },
            fetchInFridgeIngredients: { @MainActor plan in
                // Aggregate all ingredients from meal plan recipes, accounting for servings
                var aggregated: [PersistentIdentifier: (ingredient: Ingredient, quantity: Double, unit: String)] = [:]
                for day in plan.days {
                    for recipe in day.recipes {
                        let mealPlanServings = day.recipeServings[recipe.persistentModelID] ?? recipe.servings
                        let baseServings = max(recipe.servings, 1)
                        let multiplier = Double(mealPlanServings) / Double(baseServings)
                        for ri in recipe.ingredients {
                            guard let ing = ri.ingredient else { continue }
                            let id = ing.persistentModelID
                            if var existing = aggregated[id] {
                                existing.quantity += ri.quantity * multiplier
                                aggregated[id] = existing
                            } else {
                                aggregated[id] = (ingredient: ing, quantity: ri.quantity * multiplier, unit: ri.unit)
                            }
                        }
                    }
                }
                // Get non-expired fridge stock
                let fridgeItems = try context.fetch(FetchDescriptor<FridgeItem>())
                var fridgeStock: [PersistentIdentifier: Double] = [:]
                for fi in fridgeItems where !fi.isExpired {
                    guard let ing = fi.ingredient else { continue }
                    fridgeStock[ing.persistentModelID, default: 0] += fi.quantity
                }
                // Return all ingredients that have any fridge stock (fully or partially covered)
                var result: [(ingredient: Ingredient, needed: Double, have: Double, unit: String)] = []
                for (id, entry) in aggregated {
                    let stock = fridgeStock[id] ?? 0
                    if stock > 0 {
                        result.append((ingredient: entry.ingredient, needed: entry.quantity, have: stock, unit: entry.unit))
                    }
                }
                return result.sorted { $0.ingredient.name < $1.ingredient.name }
            },
            seedDefaultIngredients: { @MainActor in
                let existing = try context.fetch(FetchDescriptor<Ingredient>())
                guard existing.isEmpty else { return }
                for data in DefaultIngredients.all {
                    let ingredient = Ingredient(
                        name: data.name,
                        category: data.category,
                        defaultUnit: data.defaultUnit,
                        expiryDurationDays: data.expiryDurationDays
                    )
                    context.insert(ingredient)
                }
                try context.save()
            }
        )
    }()

    static let testValue = DatabaseClient(
        fetchRecipes: unimplemented("\(Self.self).fetchRecipes"),
        fetchRecipeById: unimplemented("\(Self.self).fetchRecipeById"),
        saveRecipe: unimplemented("\(Self.self).saveRecipe"),
        updateRecipe: unimplemented("\(Self.self).updateRecipe"),
        deleteRecipe: unimplemented("\(Self.self).deleteRecipe"),
        deleteRecipeIngredients: unimplemented("\(Self.self).deleteRecipeIngredients"),
        deleteRecipeSteps: unimplemented("\(Self.self).deleteRecipeSteps"),
        fetchIngredients: unimplemented("\(Self.self).fetchIngredients"),
        saveIngredient: unimplemented("\(Self.self).saveIngredient"),
        deleteIngredient: unimplemented("\(Self.self).deleteIngredient"),
        ingredientUsedByRecipes: unimplemented("\(Self.self).ingredientUsedByRecipes"),
        updateIngredientUnit: unimplemented("\(Self.self).updateIngredientUnit"),
        fetchMealPlans: unimplemented("\(Self.self).fetchMealPlans"),
        saveMealPlan: unimplemented("\(Self.self).saveMealPlan"),
        updateMealPlan: unimplemented("\(Self.self).updateMealPlan"),
        deleteMealPlan: unimplemented("\(Self.self).deleteMealPlan"),
        markRecipeCooked: unimplemented("\(Self.self).markRecipeCooked"),
        fetchFridgeItems: unimplemented("\(Self.self).fetchFridgeItems"),
        saveFridgeItem: unimplemented("\(Self.self).saveFridgeItem"),
        updateFridgeItem: unimplemented("\(Self.self).updateFridgeItem"),
        deleteFridgeItem: unimplemented("\(Self.self).deleteFridgeItem"),
        deductFridgeForRecipe: unimplemented("\(Self.self).deductFridgeForRecipe"),
        fetchGroceryItems: unimplemented("\(Self.self).fetchGroceryItems"),
        saveGroceryItem: unimplemented("\(Self.self).saveGroceryItem"),
        updateGroceryItem: unimplemented("\(Self.self).updateGroceryItem"),
        generateGroceryList: unimplemented("\(Self.self).generateGroceryList"),
        deleteGroceryItems: unimplemented("\(Self.self).deleteGroceryItems"),
        fetchInFridgeIngredients: unimplemented("\(Self.self).fetchInFridgeIngredients"),
        seedDefaultIngredients: unimplemented("\(Self.self).seedDefaultIngredients")
    )
}

extension DependencyValues {
    var databaseClient: DatabaseClient {
        get { self[DatabaseClient.self] }
        set { self[DatabaseClient.self] = newValue }
    }
}
