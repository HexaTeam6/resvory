import ComposableArchitecture
import Foundation
import SwiftData

// MARK: - AddFridgeItemReducer

@Reducer
struct AddFridgeItemReducer {
    @ObservableState
    struct State: Equatable {
        var availableIngredients: [Ingredient] = []
        var selectedIngredient: Ingredient?
        var quantity: Double = 1
        var purchaseDate: Date = .now
        var validationErrors: [String] = []
        var ingredientSearchText: String = ""

        var filteredIngredients: [Ingredient] {
            if ingredientSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return availableIngredients
            }
            let query = ingredientSearchText.lowercased()
            return availableIngredients.filter { $0.name.lowercased().contains(query) }
        }
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case ingredientsLoaded([Ingredient])
        case selectIngredient(Ingredient)
        case setQuantity(Double)
        case setPurchaseDate(Date)
        case ingredientSearchChanged(String)
        case saveTapped
        case saveSucceeded
        case saveFailed(String)
    }

    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.dismiss) var dismiss

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let ingredients = try await databaseClient.fetchIngredients()
                    await send(.ingredientsLoaded(ingredients))
                }
            case let .ingredientsLoaded(ingredients):
                state.availableIngredients = ingredients
                return .none
            case let .selectIngredient(ingredient):
                state.selectedIngredient = ingredient
                state.validationErrors.removeAll()
                return .none
            case let .setQuantity(qty):
                state.quantity = qty
                return .none
            case let .setPurchaseDate(date):
                state.purchaseDate = date
                return .none
            case let .ingredientSearchChanged(text):
                state.ingredientSearchText = text
                return .none
            case .saveTapped:
                guard let ingredient = state.selectedIngredient else {
                    state.validationErrors = ["Please select an ingredient"]
                    return .none
                }
                let qty = state.quantity
                let purchaseDate = state.purchaseDate
                let ing = ingredient
                return .run { send in
                    let expiry = Calendar.current.date(
                        byAdding: .day,
                        value: ing.expiryDurationDays,
                        to: purchaseDate
                    ) ?? purchaseDate
                    let item = FridgeItem(
                        ingredient: ing,
                        quantity: qty,
                        purchaseDate: purchaseDate,
                        expiryDate: expiry
                    )
                    try await databaseClient.saveFridgeItem(item)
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

// MARK: - FridgeReducer

@Reducer
struct FridgeReducer {
    @ObservableState
    struct State: Equatable {
        var fridgeItems: IdentifiedArrayOf<FridgeItem> = []
        @Presents var destination: Destination.State?

        var groupedItems: [(category: String, items: [FridgeItem])] {
            let dict = Dictionary(grouping: fridgeItems.elements) {
                $0.ingredient?.category ?? "Other"
            }
            return dict.sorted { $0.key < $1.key }.map { (category: $0.key, items: $0.value) }
        }
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case fridgeItemsLoaded([FridgeItem])
        case addFridgeItemTapped
        case reduceQuantityTapped(FridgeItem)
        case reduceQuantityConfirmed(FridgeItem, Double)
        case deleteFridgeItem(FridgeItem)
        case updateSucceeded
        case deleteSucceeded
        case whatCanICookTapped
        case destination(PresentationAction<Destination.Action>)
        case delegate(Delegate)
    }

    enum Delegate: Equatable, Sendable {
        case navigateToRecommendations
    }

    @Reducer(state: .equatable, action: .equatable)
    enum Destination {
        case addItem(AddFridgeItemReducer)
        case recommendations(RecommendationReducer)
    }

    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.notificationClient) var notificationClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let items = try await databaseClient.fetchFridgeItems()
                    await send(.fridgeItemsLoaded(items))
                }

            case let .fridgeItemsLoaded(items):
                state.fridgeItems = IdentifiedArrayOf(uniqueElements: items)
                // Schedule notifications for items expiring > 2 days from now
                return .run { _ in
                    for item in items where !item.isExpired {
                        let twoDays = Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date()
                        if item.expiryDate > twoDays {
                            try? await notificationClient.scheduleExpiryNotification(item)
                        }
                    }
                }

            case .addFridgeItemTapped:
                state.destination = .addItem(AddFridgeItemReducer.State())
                return .none

            case .reduceQuantityTapped:
                // Handled in the view via alert
                return .none

            case let .reduceQuantityConfirmed(item, amount):
                let fridgeItem = item
                let reduceAmount = amount
                return .run { send in
                    if reduceAmount >= fridgeItem.quantity {
                        try await databaseClient.deleteFridgeItem(fridgeItem)
                        await send(.deleteSucceeded)
                    } else {
                        await MainActor.run {
                            fridgeItem.quantity -= reduceAmount
                        }
                        try await databaseClient.updateFridgeItem(fridgeItem)
                        await send(.updateSucceeded)
                    }
                }

            case let .deleteFridgeItem(item):
                let fridgeItem = item
                return .run { send in
                    try await databaseClient.deleteFridgeItem(fridgeItem)
                    await send(.deleteSucceeded)
                }

            case .updateSucceeded:
                return .run { send in
                    let items = try await databaseClient.fetchFridgeItems()
                    await send(.fridgeItemsLoaded(items))
                }

            case .deleteSucceeded:
                return .run { send in
                    let items = try await databaseClient.fetchFridgeItems()
                    await send(.fridgeItemsLoaded(items))
                }

            case .whatCanICookTapped:
                state.destination = .recommendations(RecommendationReducer.State())
                return .none

            case .destination(.presented(.addItem(.saveSucceeded))):
                state.destination = nil
                return .run { send in
                    let items = try await databaseClient.fetchFridgeItems()
                    await send(.fridgeItemsLoaded(items))
                }

            case .destination:
                return .none

            case .delegate:
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
    }
}
