import SwiftUI
import ComposableArchitecture

struct RecipeListView: View {
    @Bindable var store: StoreOf<RecipeReducer>

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Recipes")
                        .font(AppFont.poppins(.bold, size: 28))
                        .foregroundStyle(Color.resvoryDark)
                    Spacer()
                    Button {
                        store.send(.addRecipeTapped)
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.resvoryOrange)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                // Search bar
                SearchBarView(
                    text: $store.searchText.sending(\.searchTextChanged),
                    placeholder: "Search recipes..."
                )
                .padding(.horizontal, 24)
                .padding(.top, 16)

                // Filter tabs
                HStack(spacing: 8) {
                    filterTab("All Recipes", tab: .all, icon: nil)
                    filterTab("Recommended", tab: .recommended, icon: nil)
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                // Recipe list
                if store.filterTab == .recommended {
                    if store.filteredRecommendations.isEmpty {
                        Spacer()
                        EmptyStateView(
                            icon: "lightbulb",
                            title: "No Recommendations",
                            message: "Add ingredients to your fridge to get recipe recommendations"
                        )
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(store.filteredRecommendations) { rec in
                                    RecommendationCardView(recommendation: rec)
                                        .onTapGesture {
                                            store.send(.recipeTapped(rec.recipe))
                                        }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 16)
                        }
                    }
                } else if store.filteredRecipes.isEmpty {
                    Spacer()
                    EmptyStateView(
                        icon: "book.closed",
                        title: "No Recipes Yet",
                        message: "Tap + to add your first recipe"
                    )
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(store.filteredRecipes, id: \.persistentModelID) { recipe in
                                RecipeCardView(recipe: recipe)
                                    .onTapGesture {
                                        store.send(.recipeTapped(recipe))
                                    }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 16)
                    }
                }
            }
            .background(Color.resvoryBackground)
            .navigationBarHidden(true)
            .onAppear {
                store.send(.onAppear)
            }
            .navigationDestination(
                item: $store.scope(state: \.destination?.detail, action: \.destination.detail)
            ) { detailStore in
                RecipeDetailView(store: detailStore)
            }
            .navigationDestination(
                item: $store.scope(state: \.destination?.addEdit, action: \.destination.addEdit)
            ) { formStore in
                RecipeFormView(store: formStore)
            }
        }
    }

    private func filterTab(_ title: String, tab: RecipeReducer.State.RecipeFilterTab, icon: String?) -> some View {
        Button {
            store.send(.filterTabChanged(tab))
        } label: {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                }
                Text(title)
            }
            .font(.custom(store.filterTab == tab ? AppFont.PoppinsWeight.semiBold.fontName : AppFont.PoppinsWeight.medium.fontName, size: 13))
            .padding(.vertical, 8)
            .padding(.horizontal, 20)
            .foregroundStyle(store.filterTab == tab ? .white : Color.resvoryOrange)
            .background(store.filterTab == tab ? Color.resvoryOrange : Color.resvoryOrangeBackground)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(store.filterTab == tab ? Color.clear : Color.resvoryOrange.opacity(0.3), lineWidth: 1)
            )
        }
    }
}


// MARK: - Recipe Card

struct RecipeCardView: View {
    let recipe: Recipe

    var body: some View {
        HStack(spacing: 14) {
            RecipeImageView(
                photoData: recipe.photoData,
                iconName: recipe.iconName,
                size: 90
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 0) {
//                Spacer()

                Text(recipe.name)
                    .font(.custom("Poppins-SemiBold", size: 16))
                    .foregroundStyle(Color.resvoryDark)

                Text("\(recipe.ingredients.count) ingredients · \(recipe.cookTimeMinutes) min")
                    .font(.custom("Poppins-Regular", size: 13))
                    .foregroundStyle(Color.resvoryGray)
                    .padding(.bottom, 8)

                HStack(spacing: 6) {
                    if !recipe.category.isEmpty {
                        CategoryTag(
                            text: recipe.category,
                            color: categoryColor(recipe.category),
                            backgroundColor: categoryBgColor(recipe.category)
                        )
                    }
                    if !recipe.difficulty.isEmpty {
                        CategoryTag(
                            text: recipe.difficulty,
                            color: difficultyColor(recipe.difficulty),
                            backgroundColor: difficultyBgColor(recipe.difficulty)
                        )
                    }
                }

//                Spacer()
            }

            Spacer()
        }
        .padding(14)
        .background(Color.resvoryCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    private func categoryColor(_ category: String) -> Color {
        switch category.lowercased() {
        case "indonesian": return Color.resvoryOrange
        case "western": return Color.resvoryBlue
        case "italian": return Color.resvoryGold
        case "japanese", "asian": return Color.resvoryGreen
        default: return Color.resvoryOrange
        }
    }

    private func categoryBgColor(_ category: String) -> Color {
        switch category.lowercased() {
        case "indonesian": return Color(red: 255/255, green: 243/255, blue: 237/255)
        case "western": return Color(red: 237/255, green: 246/255, blue: 255/255)
        case "italian": return Color(red: 255/255, green: 248/255, blue: 225/255)
        case "japanese", "asian": return Color(red: 240/255, green: 255/255, blue: 244/255)
        default: return Color(red: 255/255, green: 243/255, blue: 237/255)
        }
    }

    private func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty.lowercased() {
        case "easy": return Color.resvoryGreen
        case "medium": return Color.resvoryOrange
        case "hard": return Color.resvoryRed
        default: return Color.resvoryGray
        }
    }

    private func difficultyBgColor(_ difficulty: String) -> Color {
        switch difficulty.lowercased() {
        case "easy": return Color(red: 240/255, green: 255/255, blue: 244/255)
        case "medium": return Color(red: 255/255, green: 243/255, blue: 237/255)
        case "hard": return Color(red: 255/255, green: 245/255, blue: 245/255)
        default: return Color.resvorySearchBg
        }
    }
}

// MARK: - Recommendation Card

struct RecommendationCardView: View {
    let recommendation: RecommendationReducer.RecipeRecommendation

    var body: some View {
        HStack(spacing: 14) {
            RecipeImageView(
                photoData: recommendation.recipe.photoData,
                iconName: recommendation.recipe.iconName,
                size: 64
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(recommendation.recipe.name)
                    .font(.custom("Poppins-SemiBold", size: 15))
                    .foregroundStyle(Color.resvoryDark)
                    .lineLimit(1)

                Text("\(recommendation.recipe.ingredients.count) ingredients · \(recommendation.recipe.cookTimeMinutes) min")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)
            }

            Spacer()

            Text("\(Int(recommendation.matchPercentage * 100))%")
                .font(.custom("Poppins-SemiBold", size: 10))
                .foregroundStyle(recommendation.matchPercentage == 1.0 ? Color.resvoryGreen : Color.resvoryAmber)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(
                    recommendation.matchPercentage == 1.0
                    ? Color(red: 240/255, green: 255/255, blue: 244/255)
                    : Color(red: 255/255, green: 248/255, blue: 225/255)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .padding(14)
        .background(Color.resvoryCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    RecipeListView(
        store: Store(
            initialState: RecipeReducer.State(
                recipes: [Recipe(name: "Test", recipeDescription: "Test Description", photoData: nil, iconName: nil, category: "Indonesia", difficulty: "Hard", cookTimeMinutes: 10, servings: 2, createdAt: Date(), updatedAt: Date())]
            ),
            reducer: { RecipeReducer() }
        )
    )
}
