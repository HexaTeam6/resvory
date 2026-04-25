import ComposableArchitecture
import Foundation
import SwiftData

// MARK: - MealPlanReducer

@Reducer
struct MealPlanReducer {
    @ObservableState
    struct State: Equatable {
        var mealPlans: IdentifiedArrayOf<MealPlan> = []
        var showEditor: Bool = false
        var editingMealPlan: MealPlan?
        var editingDays: [EditingDay] = []
        var editingStartDate: Date = .now
        var validationErrors: [String] = []
        var selectRecipeForDayIndex: Int?
        var availableRecipes: [Recipe] = []
        var showSelectRecipe: Bool = false
        var selectedRecipeIds: Set<PersistentIdentifier> = []
        var recipeServings: [PersistentIdentifier: Int] = [:]
        var recipeSearchText: String = ""
        var fridgeIngredientIds: Set<PersistentIdentifier> = []
        var fridgeStock: [PersistentIdentifier: Double] = [:]
        var showGroceryList: Bool = false
        var groceryPlan: MealPlan?
        var groceryItems: [GroceryItem] = []
        var groceryInFridgeItems: [GroceryInFridgeItem] = []
        @Presents var recipeDetail: MealPlanRecipeDetailReducer.State?
        var cookedKeys: Set<CookedKey> = []
        var durationFilter: MealPlanDuration? = nil
        var hasRecipes: Bool = false
        var mealPlanToDelete: MealPlan? = nil
        var showDeleteConfirmation: Bool = false

        var filteredMealPlans: IdentifiedArrayOf<MealPlan> {
            guard let filter = durationFilter else { return mealPlans }
            return mealPlans.filter { $0.durationDays == filter.rawValue }
        }

        var unpurchasedGroceryItems: [GroceryItem] {
            groceryItems.filter { !$0.isPurchased }
        }
        var purchasedGroceryItems: [GroceryItem] {
            groceryItems.filter { $0.isPurchased }
        }

        var filteredAvailableRecipes: [Recipe] {
            if recipeSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return availableRecipes
            }
            let query = recipeSearchText.lowercased()
            return availableRecipes.filter { $0.name.lowercased().contains(query) }
        }
    }

    struct CookedKey: Equatable, Hashable, Sendable {
        let dayId: PersistentIdentifier
        let recipeId: PersistentIdentifier
    }

    struct GroceryInFridgeItem: Equatable, Identifiable {
        var id: String { ingredientName }
        let ingredientName: String
        let needed: Double
        let have: Double
        let unit: String
    }

    struct EditingDay: Equatable, Identifiable {
        var id: Int { dayIndex }
        let dayIndex: Int
        var recipes: [Recipe]
        var recipeServings: [PersistentIdentifier: Int] = [:]
    }

    enum MealPlanDuration: Int, CaseIterable, Sendable {
        case oneDay = 1
        case threeDays = 3
        case sevenDays = 7
        case fourteenDays = 14

        var label: String {
            switch self {
            case .oneDay: "1 Day"
            case .threeDays: "3 Days"
            case .sevenDays: "1 Week"
            case .fourteenDays: "2 Weeks"
            }
        }
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case createMealPlanTapped
        case selectDuration(MealPlanDuration)
        case dismissEditor
        case mealPlanTapped(MealPlan)
        case addRecipeToDay(dayIndex: Int)
        case recipesForSelectionLoaded([Recipe], Set<PersistentIdentifier>, [PersistentIdentifier: Double])
        case toggleRecipeSelection(Recipe)
        case recipeSearchChanged(String)
        case confirmRecipeSelection
        case changeServings(Recipe, Int)
        case removeRecipeFromDay(dayIndex: Int, Recipe)
        case startDateChanged(Date)
        case saveMealPlan
        case saveSucceeded
        case saveFailed(String)
        case deleteMealPlan(MealPlan)
        case deleteSucceeded
        case confirmDeleteMealPlan(MealPlan)
        case cancelDeleteMealPlan
        case mealPlansLoaded([MealPlan])
        case dismissSelectRecipe
        case viewGroceryList(MealPlan)
        case groceryItemsLoaded([GroceryItem])
        case groceryInFridgeLoaded([GroceryInFridgeItem])
        case dismissGroceryList
        case toggleGroceryPurchased(GroceryItem)
        case groceryPurchaseCompleted(GroceryItem)
        case markGroceryAsDone
        case groceryMarkDoneCompleted
        case recipeTappedInPlan(Recipe, dayId: PersistentIdentifier)
        case durationFilterTapped(MealPlanDuration?)
        case recipeDetail(PresentationAction<MealPlanRecipeDetailReducer.Action>)
        case delegate(Delegate)
        case recipesCountLoaded(Int)
        case cookedKeysLoaded(Set<CookedKey>)

        enum Delegate: Equatable, Sendable {
            case switchToGroceryTab(MealPlan)
        }
    }

    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.dismiss) var dismiss

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let plans = try await databaseClient.fetchMealPlans()
                    await send(.mealPlansLoaded(plans))
                    let recipes = try await databaseClient.fetchRecipes()
                    await send(.recipesCountLoaded(recipes.count))
                    // Load persisted cooked keys on MainActor so SwiftData
                    // relationships (days, recipes) are properly faulted in.
                    let keys: Set<CookedKey> = await MainActor.run {
                        var result: Set<CookedKey> = []
                        for plan in plans {
                            for day in plan.days {
                                for recipe in day.recipes {
                                    if day.isRecipeCooked(recipe.name) {
                                        result.insert(CookedKey(dayId: day.persistentModelID, recipeId: recipe.persistentModelID))
                                    }
                                }
                            }
                        }
                        return result
                    }
                    await send(.cookedKeysLoaded(keys))
                }

            case .createMealPlanTapped:
                state.editingMealPlan = nil
                state.editingDays = (0..<3).map { EditingDay(dayIndex: $0, recipes: []) }
                state.editingStartDate = Date()
                state.validationErrors = []
                state.showEditor = true
                return .none

            case let .selectDuration(duration):
                state.editingDays = (0..<duration.rawValue).map { EditingDay(dayIndex: $0, recipes: []) }
                state.validationErrors = []
                return .none

            case .dismissEditor:
                state.showEditor = false
                state.editingDays = []
                state.editingStartDate = .now
                state.editingMealPlan = nil
                return .none

            case let .mealPlanTapped(plan):
                state.editingMealPlan = plan
                state.editingStartDate = plan.startDate
                state.editingDays = plan.days
                    .sorted { $0.dayIndex < $1.dayIndex }
                    .map { day in
                        var servings: [PersistentIdentifier: Int] = [:]
                        for recipe in day.recipes {
                            servings[recipe.persistentModelID] = day.recipeServings[recipe.persistentModelID] ?? recipe.servings
                        }
                        return EditingDay(dayIndex: day.dayIndex, recipes: day.recipes, recipeServings: servings)
                    }
                state.validationErrors = []
                state.showEditor = true
                return .none

            case let .addRecipeToDay(dayIndex):
                state.selectRecipeForDayIndex = dayIndex
                state.recipeSearchText = ""
                // Pre-select recipes already in this day
                if let idx = state.editingDays.firstIndex(where: { $0.dayIndex == dayIndex }) {
                    state.selectedRecipeIds = Set(state.editingDays[idx].recipes.map(\.persistentModelID))
                    state.recipeServings = state.editingDays[idx].recipeServings
                } else {
                    state.selectedRecipeIds = []
                    state.recipeServings = [:]
                }
                state.showSelectRecipe = true
                return .run { send in
                    let recipes = try await databaseClient.fetchRecipes()
                    let fridgeItems = try await databaseClient.fetchFridgeItems()
                    let nonExpired = fridgeItems.filter { !$0.isExpired }
                    let fridgeIds = Set(nonExpired.compactMap { $0.ingredient?.persistentModelID })
                    var stock: [PersistentIdentifier: Double] = [:]
                    for fi in nonExpired {
                        guard let ing = fi.ingredient else { continue }
                        stock[ing.persistentModelID, default: 0] += fi.quantity
                    }
                    await send(.recipesForSelectionLoaded(recipes, fridgeIds, stock))
                }

            case let .recipesForSelectionLoaded(recipes, fridgeIds, stock):
                state.availableRecipes = recipes
                state.fridgeIngredientIds = fridgeIds
                state.fridgeStock = stock
                return .none

            case let .toggleRecipeSelection(recipe):
                let id = recipe.persistentModelID
                if state.selectedRecipeIds.contains(id) {
                    state.selectedRecipeIds.remove(id)
                    state.recipeServings.removeValue(forKey: id)
                } else {
                    state.selectedRecipeIds.insert(id)
                    state.recipeServings[id] = recipe.servings
                }
                return .none

            case let .changeServings(recipe, servings):
                let step = recipe.servings
                let clamped = max(step, servings)
                state.recipeServings[recipe.persistentModelID] = clamped
                return .none

            case let .recipeSearchChanged(text):
                state.recipeSearchText = text
                return .none

            case .confirmRecipeSelection:
                guard let dayIndex = state.selectRecipeForDayIndex,
                      let idx = state.editingDays.firstIndex(where: { $0.dayIndex == dayIndex }) else {
                    state.showSelectRecipe = false
                    state.selectRecipeForDayIndex = nil
                    return .none
                }
                let selectedIds = state.selectedRecipeIds
                let selectedRecipes = state.availableRecipes.filter { selectedIds.contains($0.persistentModelID) }
                state.editingDays[idx].recipes = selectedRecipes
                state.editingDays[idx].recipeServings = state.recipeServings
                state.showSelectRecipe = false
                state.selectRecipeForDayIndex = nil
                return .none

            case let .removeRecipeFromDay(dayIndex, recipe):
                if let idx = state.editingDays.firstIndex(where: { $0.dayIndex == dayIndex }) {
                    state.editingDays[idx].recipes.removeAll { $0 == recipe }
                }
                return .none

            case let .startDateChanged(date):
                state.editingStartDate = date
                return .none

            case .saveMealPlan:
                let hasAnyRecipe = state.editingDays.contains { !$0.recipes.isEmpty }
                if !hasAnyRecipe {
                    state.validationErrors = ["Minimal 1 resep harus ditambahkan"]
                    return .none
                }
                state.validationErrors = []
                let days = state.editingDays
                let duration = days.count
                let startDate = state.editingStartDate
                let existingPlan = state.editingMealPlan

                return .run { send in
                    if let plan = existingPlan {
                        // Update existing plan
                        plan.title = "Meal Plan \(duration) Days"
                        plan.durationDays = duration
                        plan.startDate = startDate

                        // Remove old days
                        for oldDay in plan.days {
                            oldDay.recipes = []
                        }
                        try await databaseClient.updateMealPlan(plan)

                        // Clear and rebuild days
                        let existingDays = plan.days.sorted { $0.dayIndex < $1.dayIndex }

                        // Remove extra days if duration decreased
                        for oldDay in existingDays where oldDay.dayIndex >= duration {
                            plan.days.removeAll { $0.dayIndex == oldDay.dayIndex }
                        }

                        // Add or update days
                        for day in days {
                            if let mealDay = plan.days.first(where: { $0.dayIndex == day.dayIndex }) {
                                mealDay.recipes = day.recipes
                                for (recipeId, servings) in day.recipeServings {
                                    mealDay.setServings(servings, for: recipeId)
                                }
                            } else {
                                let mealDay = MealPlanDay(dayIndex: day.dayIndex, mealPlan: plan)
                                mealDay.recipes = day.recipes
                                for (recipeId, servings) in day.recipeServings {
                                    mealDay.setServings(servings, for: recipeId)
                                }
                                plan.days.append(mealDay)
                            }
                        }

                        try await databaseClient.updateMealPlan(plan)
                    } else {
                        // Create new plan without recipe references first
                        let plan = MealPlan(
                            title: "Meal Plan \(duration) Days",
                            durationDays: duration,
                            startDate: startDate
                        )
                        for day in days {
                            let mealDay = MealPlanDay(dayIndex: day.dayIndex, mealPlan: plan)
                            plan.days.append(mealDay)
                        }
                        try await databaseClient.saveMealPlan(plan)

                        // Now attach recipes (objects are all managed now)
                        let sortedDays = plan.days.sorted { $0.dayIndex < $1.dayIndex }
                        for day in days {
                            if let mealDay = sortedDays.first(where: { $0.dayIndex == day.dayIndex }) {
                                mealDay.recipes = day.recipes
                                for (recipeId, servings) in day.recipeServings {
                                    mealDay.setServings(servings, for: recipeId)
                                }
                            }
                        }
                        try await databaseClient.updateMealPlan(plan)
                    }
                    await send(.saveSucceeded)
                } catch: { error, send in
                    await send(.saveFailed(error.localizedDescription))
                }

            case .saveSucceeded:
                state.editingDays = []
                state.editingStartDate = .now
                state.editingMealPlan = nil
                state.showEditor = false
                return .run { send in
                    let plans = try await databaseClient.fetchMealPlans()
                    await send(.mealPlansLoaded(plans))
                }

            case let .saveFailed(msg):
                state.validationErrors = [msg]
                return .none

            case let .confirmDeleteMealPlan(plan):
                state.mealPlanToDelete = plan
                state.showDeleteConfirmation = true
                return .none

            case .cancelDeleteMealPlan:
                state.mealPlanToDelete = nil
                state.showDeleteConfirmation = false
                return .none

            case let .deleteMealPlan(plan):
                // Remove from state immediately to prevent accessing deleted objects
                state.mealPlans.remove(id: plan.persistentModelID)
                state.mealPlanToDelete = nil
                state.showDeleteConfirmation = false
                return .run { send in
                    // Delete associated grocery items first (but not fridge items)
                    try await databaseClient.deleteGroceryItems(plan)
                    try await databaseClient.deleteMealPlan(plan)
                    await send(.deleteSucceeded)
                }

            case .deleteSucceeded:
                return .run { send in
                    let plans = try await databaseClient.fetchMealPlans()
                    await send(.mealPlansLoaded(plans))
                }

            case let .mealPlansLoaded(plans):
                state.mealPlans = IdentifiedArrayOf(uniqueElements: plans)
                return .none

            case .dismissSelectRecipe:
                state.showSelectRecipe = false
                state.selectRecipeForDayIndex = nil
                return .none

            case let .viewGroceryList(plan):
                state.groceryPlan = plan
                state.showGroceryList = true
                let p = plan
                return .run { send in
                    let existing = try await databaseClient.fetchGroceryItems(p)
                    if existing.isEmpty {
                        let items = try await databaseClient.generateGroceryList(p)
                        await send(.groceryItemsLoaded(items))
                    } else {
                        await send(.groceryItemsLoaded(existing))
                    }
                    let inFridge = try await databaseClient.fetchInFridgeIngredients(p)
                    let mapped = inFridge.map { GroceryInFridgeItem(ingredientName: $0.ingredient.name, needed: $0.needed, have: $0.have, unit: $0.unit) }
                    await send(.groceryInFridgeLoaded(mapped))
                }

            case let .groceryItemsLoaded(items):
                state.groceryItems = items
                return .none

            case let .groceryInFridgeLoaded(items):
                state.groceryInFridgeItems = items
                return .none

            case .dismissGroceryList:
                state.showGroceryList = false
                state.groceryPlan = nil
                state.groceryItems = []
                state.groceryInFridgeItems = []
                return .none

            case let .toggleGroceryPurchased(item):
                let groceryItem = item
                return .run { send in
                    await MainActor.run {
                        groceryItem.isPurchased.toggle()
                    }
                    try await databaseClient.updateGroceryItem(groceryItem)
                    await send(.groceryPurchaseCompleted(groceryItem))
                }

            case .groceryPurchaseCompleted:
                return .none

            case .markGroceryAsDone:
                guard let plan = state.groceryPlan else { return .none }
                let boughtItems = state.purchasedGroceryItems
                return .run { send in
                    // Add all bought items to fridge
                    for item in boughtItems {
                        if let ingredient = item.ingredient {
                            let expiry = Calendar.current.date(
                                byAdding: .day,
                                value: ingredient.expiryDurationDays,
                                to: Date()
                            ) ?? Date()
                            let fridgeItem = FridgeItem(
                                ingredient: ingredient,
                                quantity: item.totalQuantity,
                                expiryDate: expiry
                            )
                            try await databaseClient.saveFridgeItem(fridgeItem)
                        }
                    }
                    // Mark plan as grocery completed
                    plan.isGroceryCompleted = true
                    try await databaseClient.updateMealPlan(plan)
                    await send(.groceryMarkDoneCompleted)
                }

            case .groceryMarkDoneCompleted:
                if let plan = state.groceryPlan {
                    plan.isGroceryCompleted = true
                }
                return .none

            case .delegate:
                return .none

            case let .recipesCountLoaded(count):
                state.hasRecipes = count > 0
                return .none

            case let .cookedKeysLoaded(keys):
                state.cookedKeys = keys
                return .none

            case let .durationFilterTapped(duration):
                if state.durationFilter == duration {
                    state.durationFilter = nil
                } else {
                    state.durationFilter = duration
                }
                return .none

            case let .recipeTappedInPlan(recipe, dayId):
                let key = CookedKey(dayId: dayId, recipeId: recipe.persistentModelID)
                state.recipeDetail = MealPlanRecipeDetailReducer.State(
                    recipe: recipe,
                    dayId: dayId,
                    isCooked: state.cookedKeys.contains(key)
                )
                return .none

            case .recipeDetail(.presented(.cookSucceeded)):
                if let detail = state.recipeDetail {
                    let key = CookedKey(dayId: detail.dayId, recipeId: detail.recipe.persistentModelID)
                    state.cookedKeys.insert(key)
                }
                return .none

            case .recipeDetail:
                return .none
            }
        }
        .ifLet(\.$recipeDetail, action: \.recipeDetail) {
            MealPlanRecipeDetailReducer()
        }
    }
}
