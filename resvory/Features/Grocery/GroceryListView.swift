import SwiftUI
import ComposableArchitecture

struct GroceryListView: View {
    @Bindable var store: StoreOf<GroceryReducer>

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Groceries")
                        .font(.custom("Playfair Display", size: 32).weight(.bold))
                        .foregroundStyle(Color.resvoryDark)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                if store.availableMealPlans.isEmpty {
                    Spacer()
                    EmptyStateView(
                        icon: "cart",
                        title: "No Grocery List",
                        message: "Create a meal plan first to generate a grocery list"
                    )
                    Spacer()
                } else {
                    Text("Select a meal plan to view its grocery list")
                        .font(.custom("Poppins-Regular", size: 13))
                        .foregroundStyle(Color.resvoryGray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 4)

                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(store.availableMealPlans, id: \.persistentModelID) { plan in
                                GroceryPlanCard(plan: plan) {
                                    store.send(.selectMealPlan(plan))
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        store.send(.deleteGroceryPlan(plan))
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 16)
                    }
                }
            }
            .background(Color.resvoryBackground)
            .navigationBarHidden(true)
            .onAppear { store.send(.onAppear) }
            .navigationDestination(isPresented: Binding(
                get: { store.showDetail },
                set: { if !$0 { store.send(.dismissDetail) } }
            )) {
                GroceryDetailView(store: store)
            }
        }
    }
}

// MARK: - Grocery Plan Card

struct GroceryPlanCard: View {
    let plan: MealPlan
    let onTap: () -> Void

    private var totalRecipes: Int {
        var ids = Set<String>()
        for day in plan.days {
            for recipe in day.recipes {
                ids.insert(recipe.name)
            }
        }
        return ids.count
    }

    private var totalIngredients: Int {
        var ids = Set<String>()
        for day in plan.days {
            for recipe in day.recipes {
                for ri in recipe.ingredients {
                    if let name = ri.ingredient?.name {
                        ids.insert(name)
                    }
                }
            }
        }
        return ids.count
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Icon
                Image(systemName: "calendar")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.resvoryOrange)
                    .frame(width: 44, height: 44)
                    .background(Color.resvoryOrange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                // Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title)
                        .font(.custom("Poppins-SemiBold", size: 15))
                        .foregroundStyle(Color.resvoryDark)
                    Text("\(plan.durationDays) days · \(totalRecipes) recipes · \(totalIngredients) ingredients")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundStyle(Color.resvoryGray)
                }

                Spacer()

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.resvoryGray.opacity(0.4))
            }
            .padding(16)
            .background(Color.resvoryCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
    }
}

// MARK: - Grocery Detail View

struct GroceryDetailView: View {
    @Bindable var store: StoreOf<GroceryReducer>
    @Environment(\.dismiss) private var dismiss
    @State private var showCategoryFAB: Bool = true
    @State private var currentCategoryIndex: Int = 0
    @State private var visibleCategoryIndices: Set<Int> = []

    private var isCompleted: Bool {
        store.activeMealPlan?.isGroceryCompleted ?? false
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header with progress
            HStack {
                Text("Groceries")
                    .font(.custom("Playfair Display", size: 28).weight(.bold))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
                if isCompleted {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                        Text("Done")
                            .font(.custom("Poppins-SemiBold", size: 13))
                    }
                    .foregroundStyle(Color.resvoryGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(red: 240/255, green: 255/255, blue: 244/255))
                    .clipShape(Capsule())
                } else {
                    Button { store.send(.refreshGroceryList) } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.resvoryOrange)
                            .frame(width: 32, height: 32)
                            .background(Color.resvoryOrange.opacity(0.08))
                            .clipShape(Circle())
                    }

                    Text("\(store.purchasedItems.count)/\(store.groceryItems.count) bought")
                        .font(.custom("Poppins-SemiBold", size: 13))
                        .foregroundStyle(Color.resvoryGreen)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(red: 240/255, green: 255/255, blue: 244/255))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            if let plan = store.activeMealPlan {
                let endDate = Calendar.current.date(byAdding: .day, value: plan.durationDays, to: plan.startDate) ?? plan.startDate
                let fmt: DateFormatter = {
                    let f = DateFormatter()
                    f.dateFormat = "MMM d"
                    return f
                }()
                Text("From: \(plan.title) · \(fmt.string(from: plan.startDate))–\(fmt.string(from: endDate))")
                    .font(.custom("Poppins-Regular", size: 13))
                    .foregroundStyle(Color.resvoryGray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
            }

            if store.groceryItems.isEmpty && store.inFridgeItems.isEmpty {
                Spacer()
                EmptyStateView(
                    icon: "cart",
                    title: "No Groceries Needed",
                    message: "All ingredients are already in your fridge"
                )
                Spacer()
            } else {
                ScrollViewReader { proxy in
                    ZStack(alignment: .bottomTrailing) {
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                                // Categorized TO BUY
                                if !store.unpurchasedItems.isEmpty {
                                    let grouped = groupedByCategory(store.unpurchasedItems)
                                    ForEach(Array(grouped.enumerated()), id: \.element.category) { index, group in
                                        Section {
                                            ForEach(Array(group.items.enumerated()), id: \.element.persistentModelID) { itemIndex, item in
                                                GroceryItemRow(item: item, isPurchased: false, isDisabled: isCompleted) {
                                                    store.send(.togglePurchased(item))
                                                }
                                                .padding(.horizontal, 20)
                                                .padding(.top, 8)
                                                .id("cat-\(index)-item-\(itemIndex)")
                                                .onAppear {
                                                    if itemIndex == 0 {
                                                        visibleCategoryIndices.insert(index)
                                                        currentCategoryIndex = visibleCategoryIndices.min() ?? 0
                                                    }
                                                }
                                                .onDisappear {
                                                    if itemIndex == 0 {
                                                        visibleCategoryIndices.remove(index)
                                                        if let minVisible = visibleCategoryIndices.min() {
                                                            currentCategoryIndex = minVisible
                                                        }
                                                    }
                                                }
                                            }
                                        } header: {
                                            HStack(spacing: 8) {
                                                RoundedRectangle(cornerRadius: 2)
                                                    .fill(categoryAccentColor(group.category))
                                                    .frame(width: 4, height: 16)
                                                Text(group.category.isEmpty ? "OTHER" : group.category.uppercased())
                                                    .font(.custom("Poppins-SemiBold", size: 13))
                                                    .foregroundStyle(Color.resvoryDark)
                                                Text("\(group.items.count) \(group.items.count == 1 ? "item" : "items")")
                                                    .font(.custom("Poppins-Regular", size: 12))
                                                    .foregroundStyle(Color.resvoryGray)
                                                Spacer()
                                            }
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 10)
                                            .background(Color.resvoryBackground)
                                            .id("category-\(group.category)")
                                        }
                                    }
                                }

                                // BOUGHT
                                if !store.purchasedItems.isEmpty {
                                    Section {
                                        ForEach(store.purchasedItems, id: \.persistentModelID) { item in
                                            GroceryItemRow(item: item, isPurchased: true, isDisabled: isCompleted) {
                                                store.send(.togglePurchased(item))
                                            }
                                            .padding(.horizontal, 20)
                                            .padding(.top, 8)
                                        }
                                    } header: {
                                        Text("BOUGHT")
                                            .font(.custom("Poppins-SemiBold", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                            .tracking(1)
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 10)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color.resvoryBackground)
                                    }
                                }

                                // ALREADY IN FRIDGE
                                if !store.inFridgeItems.isEmpty {
                                    Section {
                                        ForEach(store.inFridgeItems) { item in
                                            InFridgeItemRow(item: item)
                                                .padding(.horizontal, 20)
                                                .padding(.top, 8)
                                        }
                                    } header: {
                                        Text("ALREADY IN FRIDGE")
                                            .font(.custom("Poppins-SemiBold", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                            .tracking(1)
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 10)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color.resvoryBackground)
                                    }
                                }

                                // Bottom sentinel to detect scroll position
                                Color.clear.frame(height: 1)
                                    .id("grocery-bottom")
                                    .onAppear { showCategoryFAB = false }
                                    .onDisappear { showCategoryFAB = true }
                            }
                            .padding(.bottom, 120)
                        }

                        // Floating category nav button — bottom right
                        if showCategoryFAB && !store.unpurchasedItems.isEmpty {
                            let categories = groupedByCategory(store.unpurchasedItems)
                            if categories.count > 1 && currentCategoryIndex < categories.count - 1 {
                                let nextIndex = currentCategoryIndex + 1
                                let nextCat = categories[nextIndex]
                                Button {
                                    withAnimation {
                                        proxy.scrollTo("category-\(nextCat.category)", anchor: .top)
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12, weight: .bold))
                                        Text("Next: \(nextCat.category)")
                                            .font(.custom("Poppins-SemiBold", size: 13))
                                        Text("\(nextCat.items.count)")
                                            .font(.custom("Poppins-SemiBold", size: 10))
                                            .frame(width: 20, height: 20)
                                            .background(Color.white.opacity(0.2))
                                            .clipShape(Circle())
                                    }
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.resvoryDark)
                                    .clipShape(Capsule())
                                    .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
                                }
                                .padding(.trailing, 20)
                                .padding(.bottom, 30)
                                .transition(.opacity.combined(with: .scale))
                            }
                        }
                    }
                }

                // Mark as Done footer
                VStack(spacing: 8) {
                    if !isCompleted {
                        HStack(spacing: 6) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 12))
                            Text("Marking as done will add all bought items to your fridge")
                                .font(.custom("Poppins-Regular", size: 11))
                        }
                        .foregroundStyle(Color.resvoryGray)
                    }

                    Button {
                        store.send(.markAsDone)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                            Text(isCompleted ? "Groceries Done" : "Mark Groceries as Done")
                                .font(.custom("Poppins-SemiBold", size: 16))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isCompleted ? Color.resvoryGray.opacity(0.4) : Color.resvoryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(isCompleted)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .padding(.top, 12)
                .background(
                    LinearGradient(
                        colors: [Color.resvoryBackground.opacity(0), Color.resvoryBackground],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 40)
                    .offset(y: -40),
                    alignment: .top
                )
            }
        }
        .background(Color.resvoryBackground)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { store.send(.detailOnAppear) }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.resvoryDark)
                        .frame(width: 36, height: 36)
                        .background(Color.resvorySearchBg)
                        .clipShape(Circle())
                }
            }
        }
    }
}

// MARK: - Grocery Item Row

struct GroceryItemRow: View {
    let item: GroceryItem
    let isPurchased: Bool
    var isDisabled: Bool = false
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onToggle) {
                Image(systemName: isPurchased ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isPurchased ? Color.resvoryGreen : Color.resvoryGray.opacity(0.4))
                    .font(.system(size: 24))
            }
            .buttonStyle(.plain)
            .disabled(isDisabled)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.ingredient?.name ?? "Unknown")
                    .font(.custom("Poppins-SemiBold", size: 15))
                    .strikethrough(isPurchased)
                    .foregroundStyle(isPurchased ? Color.resvoryGray : Color.resvoryDark)

                if isPurchased {
                    Text("Bought")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundStyle(Color.resvoryGreen)
                } else {
                    let recipeNames = recipesUsing(item: item)
                    Text("Used in: \(recipeNames.isEmpty ? "—" : recipeNames)")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundStyle(Color.resvoryGray)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(formatQty(item.totalQuantity)) \(item.unit)")
                    .font(.custom("Poppins-SemiBold", size: 15))
                    .foregroundStyle(isPurchased ? Color.resvoryGray : Color.resvoryOrange)

                if item.fridgeCovered > 0 && !isPurchased {
                    Text("of \(formatQty(item.neededQuantity)) needed")
                        .font(.custom("Poppins-Regular", size: 11))
                        .foregroundStyle(Color.resvoryGray)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(isPurchased ? Color(red: 240/255, green: 255/255, blue: 244/255).opacity(0.5) : Color.resvoryCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(isPurchased ? 0 : 0.03), radius: 6, x: 0, y: 2)
    }

    private func recipesUsing(item: GroceryItem) -> String {
        guard let plan = item.mealPlan, let ingredient = item.ingredient else { return "" }
        let ingredientId = ingredient.persistentModelID
        var recipeNames: Set<String> = []
        for day in plan.days {
            for recipe in day.recipes {
                if recipe.ingredients.contains(where: { $0.ingredient?.persistentModelID == ingredientId }) {
                    recipeNames.insert(recipe.name)
                }
            }
        }
        let sorted = recipeNames.sorted()
        if sorted.count <= 3 {
            return sorted.joined(separator: ", ")
        }
        return sorted.prefix(3).joined(separator: ", ") + " +\(sorted.count - 3) more"
    }
}

// MARK: - In Fridge Item Row

struct InFridgeItemRow: View {
    let item: GroceryReducer.InFridgeItem

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.resvoryGreen)
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.ingredientName)
                    .font(.custom("Poppins-Medium", size: 15))
                    .foregroundStyle(Color.resvoryGreen)
                Text("Need \(formatQty(item.needed)) \(item.unit) · Have \(formatQty(item.have)) \(item.unit)")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)
            }

            Spacer()

            Text("In stock")
                .font(.custom("Poppins-Medium", size: 11))
                .foregroundStyle(Color.resvoryGreen)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.resvoryGreen.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.resvoryGreen.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.resvoryGreen.opacity(0.15), lineWidth: 1)
        )
    }
}

// MARK: - Grocery Category Helpers

private struct GroceryCategoryGroup {
    let category: String
    let items: [GroceryItem]
}

private func groupedByCategory(_ items: [GroceryItem]) -> [GroceryCategoryGroup] {
    let dict = Dictionary(grouping: items) { $0.ingredient?.category ?? "" }
    return dict.keys.sorted {
        ingredientCategorySortIndex($0) < ingredientCategorySortIndex($1)
    }.map { GroceryCategoryGroup(category: $0, items: dict[$0] ?? []) }
}

private let categoryColors: [String: Color] = [
    "Protein": Color.resvoryOrange,
    "Vegetables": Color.resvoryGreen,
    "Fruits": Color.resvoryGold,
    "Spices": Color.resvoryAmber,
    "Sauce": Color.resvoryGreen,
    "Dairy": Color.resvoryBlue,
    "Oil & Fat": Color.resvoryGold,
    "Grains": Color(red: 244/255, green: 162/255, blue: 97/255),
]

private func categoryAccentColor(_ category: String) -> Color {
    categoryColors[category] ?? Color.resvoryOrange
}

#Preview {
    GroceryDetailView(
        store: Store(
            initialState: GroceryReducer.State(
                groceryItems: [
                    GroceryItem(
                        ingredient: Ingredient(name: "Nasi", defaultUnit: "kg", expiryDurationDays: 7),
                        totalQuantity: 20, neededQuantity: 30, unit: "kg", isPurchased: false, mealPlan: nil
                    )
                ]
            ),
            reducer: { GroceryReducer() }
        )
    )
}
