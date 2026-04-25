import ComposableArchitecture
import Foundation
import SwiftData

@Reducer
struct GroceryReducer {
    @ObservableState
    struct State: Equatable {
        var groceryItems: IdentifiedArrayOf<GroceryItem> = []
        var activeMealPlan: MealPlan?
        var showDetail: Bool = false
        var availableMealPlans: [MealPlan] = []
        var inFridgeItems: [InFridgeItem] = []

        var unpurchasedItems: [GroceryItem] {
            groceryItems.filter { !$0.isPurchased }
        }
        var purchasedItems: [GroceryItem] {
            groceryItems.filter { $0.isPurchased }
        }
        var allPurchased: Bool {
            !groceryItems.isEmpty && unpurchasedItems.isEmpty
        }
    }

    struct InFridgeItem: Equatable, Identifiable {
        var id: String { ingredientName }
        let ingredientName: String
        let needed: Double
        let have: Double
        let unit: String
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case mealPlansLoaded([MealPlan])
        case selectMealPlan(MealPlan)
        case detailOnAppear
        case dismissDetail
        case groceryItemsLoaded([GroceryItem])
        case inFridgeItemsLoaded([InFridgeItem])
        case togglePurchased(GroceryItem)
        case purchaseCompleted(GroceryItem)
        case markAsDone
        case markDoneCompleted
        case refreshGroceryList
        case deleteGroceryPlan(MealPlan)
        case deleteGroceryPlanSucceeded
    }

    @Dependency(\.databaseClient) var databaseClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let plans = try await databaseClient.fetchMealPlans()
                    await send(.mealPlansLoaded(plans))
                }

            case let .mealPlansLoaded(plans):
                state.availableMealPlans = plans
                return .none

            case let .selectMealPlan(plan):
                state.activeMealPlan = plan
                state.showDetail = true
                state.groceryItems = []
                state.inFridgeItems = []
                let p = plan
                return .run { send in
                    let existing = try await databaseClient.fetchGroceryItems(p)
                    if !existing.isEmpty {
                        await send(.groceryItemsLoaded(existing))
                    } else {
                        let items = try await databaseClient.generateGroceryList(p)
                        await send(.groceryItemsLoaded(items))
                    }
                    let inFridge = try await databaseClient.fetchInFridgeIngredients(p)
                    let mapped = inFridge.map { InFridgeItem(ingredientName: $0.ingredient.name, needed: $0.needed, have: $0.have, unit: $0.unit) }
                    await send(.inFridgeItemsLoaded(mapped))
                }

            case .dismissDetail:
                state.showDetail = false
                state.activeMealPlan = nil
                state.groceryItems = []
                state.inFridgeItems = []
                return .none

            case .detailOnAppear:
                guard let plan = state.activeMealPlan else { return .none }
                state.groceryItems = []
                state.inFridgeItems = []
                let p = plan
                return .run { send in
                    let existing = try await databaseClient.fetchGroceryItems(p)
                    if !existing.isEmpty {
                        await send(.groceryItemsLoaded(existing))
                    } else {
                        let items = try await databaseClient.generateGroceryList(p)
                        await send(.groceryItemsLoaded(items))
                    }
                    let inFridge = try await databaseClient.fetchInFridgeIngredients(p)
                    let mapped = inFridge.map { InFridgeItem(ingredientName: $0.ingredient.name, needed: $0.needed, have: $0.have, unit: $0.unit) }
                    await send(.inFridgeItemsLoaded(mapped))
                }

            case let .groceryItemsLoaded(items):
                state.groceryItems = IdentifiedArrayOf(uniqueElements: items)
                return .none

            case let .inFridgeItemsLoaded(items):
                state.inFridgeItems = items
                return .none

            case let .togglePurchased(item):
                let groceryItem = item
                return .run { send in
                    await MainActor.run {
                        groceryItem.isPurchased.toggle()
                    }
                    try await databaseClient.updateGroceryItem(groceryItem)
                    await send(.purchaseCompleted(groceryItem))
                }

            case .purchaseCompleted:
                return .none

            case .refreshGroceryList:
                guard let plan = state.activeMealPlan, !plan.isGroceryCompleted else { return .none }
                state.groceryItems = []
                state.inFridgeItems = []
                let p = plan
                return .run { send in
                    let items = try await databaseClient.generateGroceryList(p)
                    await send(.groceryItemsLoaded(items))
                    let inFridge = try await databaseClient.fetchInFridgeIngredients(p)
                    let mapped = inFridge.map { InFridgeItem(ingredientName: $0.ingredient.name, needed: $0.needed, have: $0.have, unit: $0.unit) }
                    await send(.inFridgeItemsLoaded(mapped))
                }

            case .markAsDone:
                guard let plan = state.activeMealPlan else { return .none }
                let boughtItems = state.purchasedItems
                return .run { send in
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
                    plan.isGroceryCompleted = true
                    try await databaseClient.updateMealPlan(plan)
                    await send(.markDoneCompleted)
                }

            case .markDoneCompleted:
                if let plan = state.activeMealPlan {
                    plan.isGroceryCompleted = true
                }
                return .none

            case let .deleteGroceryPlan(plan):
                let p = plan
                return .run { send in
                    try await databaseClient.deleteGroceryItems(p)
                    await send(.deleteGroceryPlanSucceeded)
                }

            case .deleteGroceryPlanSucceeded:
                return .run { send in
                    let plans = try await databaseClient.fetchMealPlans()
                    await send(.mealPlansLoaded(plans))
                }
            }
        }
    }
}
