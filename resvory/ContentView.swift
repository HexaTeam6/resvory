//
//  ContentView.swift
//  resvory
//
//  Created by Abdur Rachman Wahed on 15/03/26.
//

import SwiftUI
import ComposableArchitecture

struct ContentView: View {
    @Bindable var store: StoreOf<AppReducer>
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        if !hasCompletedOnboarding {
            OnboardingView()
                .preferredColorScheme(.light)
        } else {
            mainTabView
                .preferredColorScheme(.light)
        }
    }

    private var mainTabView: some View {
        TabView(selection: $store.selectedTab.sending(\.selectTab)) {
            RecipeListView(
                store: store.scope(state: \.recipes, action: \.recipes)
            )
            .tabItem {
                Image(systemName: "menucard")
                Text("Recipes")
            }
            .tag(AppReducer.Tab.recipes)

            IngredientListView(
                store: store.scope(state: \.ingredients, action: \.ingredients)
            )
            .tabItem {
                Image(systemName: "atom")
                Text("Ingredients")
            }
            .tag(AppReducer.Tab.ingredients)

            MealPlanListView(
                store: store.scope(state: \.mealPlan, action: \.mealPlan)
            )
            .tabItem {
                Image(systemName: "calendar")
                Text("Meal Plan")
            }
            .tag(AppReducer.Tab.mealPlan)

            GroceryListView(
                store: store.scope(state: \.grocery, action: \.grocery)
            )
            .tabItem {
                Image(systemName: "checklist")
                Text("Groceries")
            }
            .tag(AppReducer.Tab.grocery)

            FridgeListView(
                store: store.scope(state: \.fridge, action: \.fridge)
            )
            .tabItem {
                Image(systemName: "refrigerator")
                Text("Fridge")
            }
            .tag(AppReducer.Tab.fridge)
        }
        .tint(Color.resvoryOrange)
        .onAppear { store.send(.onAppear) }
    }
}
