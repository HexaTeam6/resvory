import ComposableArchitecture
import Foundation

@Reducer
struct AppReducer {
    @ObservableState
    struct State: Equatable {
        var selectedTab: Tab = .recipes
        var recipes = RecipeReducer.State()
        var ingredients = IngredientReducer.State()
        var mealPlan = MealPlanReducer.State()
        var grocery = GroceryReducer.State()
        var fridge = FridgeReducer.State()

        var isTabBarHidden: Bool {
            recipes.destination != nil
            || ingredients.destination != nil
            || fridge.destination != nil
            || mealPlan.showEditor
            || mealPlan.showGroceryList
            || grocery.showDetail
        }
    }

    enum Tab: Hashable, Sendable {
        case recipes, ingredients, mealPlan, grocery, fridge
    }

    enum Action: Equatable, Sendable {
        case onAppear
        case notificationAuthResult(Bool)
        case selectTab(Tab)
        case recipes(RecipeReducer.Action)
        case ingredients(IngredientReducer.Action)
        case mealPlan(MealPlanReducer.Action)
        case grocery(GroceryReducer.Action)
        case fridge(FridgeReducer.Action)
    }

    @Dependency(\.notificationClient) var notificationClient

    var body: some ReducerOf<Self> {
        Scope(state: \.recipes, action: \.recipes) {
            RecipeReducer()
        }
        Scope(state: \.ingredients, action: \.ingredients) {
            IngredientReducer()
        }
        Scope(state: \.mealPlan, action: \.mealPlan) {
            MealPlanReducer()
        }
        Scope(state: \.grocery, action: \.grocery) {
            GroceryReducer()
        }
        Scope(state: \.fridge, action: \.fridge) {
            FridgeReducer()
        }
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    let granted = try await notificationClient.requestAuthorization()
                    await send(.notificationAuthResult(granted))
                } catch: { _, send in
                    await send(.notificationAuthResult(false))
                }
            case .notificationAuthResult:
                return .none
            case let .selectTab(tab):
                let previousTab = state.selectedTab
                state.selectedTab = tab
                // Refresh grocery detail when switching back to grocery tab
                if tab == .grocery && previousTab != .grocery && state.grocery.activeMealPlan != nil {
                    return .send(.grocery(.detailOnAppear))
                }
                return .none
            case .recipes, .ingredients, .grocery, .fridge:
                return .none
            case .mealPlan(.delegate(.switchToGroceryTab)):
                return .none
            case .mealPlan:
                return .none
            }
        }
    }
}
