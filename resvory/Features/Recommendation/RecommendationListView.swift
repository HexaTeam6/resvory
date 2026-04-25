import SwiftUI
import ComposableArchitecture

struct RecommendationListView: View {
    @Bindable var store: StoreOf<RecommendationReducer>
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Custom header with back button
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.resvoryDark)
                        .frame(width: 40, height: 40)
                        .background(Color.resvorySearchBg)
                        .clipShape(Circle())
                }
                Text("Recommendations")
                    .font(.custom("Playfair Display", size: 28).weight(.bold))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)

            // Search bar
            SearchBarView(
                text: $store.searchText.sending(\.searchTextChanged),
                placeholder: "Search recipes..."
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 12)

            if store.filteredRecommendations.isEmpty {
                Spacer()
                EmptyStateView(
                    icon: "lightbulb",
                    title: "No Recommendations",
                    message: "Add ingredients to your fridge and recipes to get recommendations"
                )
                Spacer()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if !store.fullMatchRecipes.isEmpty {
                            recommendationSection(
                                "100% Match",
                                subtitle: "All ingredients available",
                                dotColor: Color.resvoryGreen,
                                borderColor: Color.resvoryGreen,
                                items: store.fullMatchRecipes
                            )
                        }
                        if !store.partialMatchRecipes.isEmpty {
                            recommendationSection(
                                "Partial Match",
                                subtitle: "Some ingredients needed",
                                dotColor: Color.resvoryAmber,
                                borderColor: Color.resvoryAmber,
                                items: store.partialMatchRecipes
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .background(Color.resvoryBackground)
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { store.send(.onAppear) }
    }

    // MARK: - Section

    @ViewBuilder
    private func recommendationSection(
        _ title: String,
        subtitle: String,
        dotColor: Color,
        borderColor: Color,
        items: [RecommendationReducer.RecipeRecommendation]
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            HStack(spacing: 8) {
                Circle()
                    .fill(dotColor)
                    .frame(width: 10, height: 10)
                Text(title)
                    .font(.custom("Poppins-SemiBold", size: 17))
                    .foregroundStyle(Color.resvoryDark)
                Text(subtitle)
                    .font(.custom("Poppins-Regular", size: 13))
                    .foregroundStyle(Color.resvoryGray)
            }

            ForEach(items) { rec in
                recommendationCard(rec, borderColor: borderColor)
            }
        }
    }

    // MARK: - Card

    @ViewBuilder
    private func recommendationCard(
        _ rec: RecommendationReducer.RecipeRecommendation,
        borderColor: Color
    ) -> some View {
        HStack(spacing: 0) {
            // Left colored border
            RoundedRectangle(cornerRadius: 2)
                .fill(borderColor)
                .frame(width: 4)
                .padding(.vertical, 12)

            HStack(spacing: 14) {
                // Gradient recipe image
                recipeGradientImage(rec)

                VStack(alignment: .leading, spacing: 4) {
                    Text(rec.recipe.name)
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundStyle(Color.resvoryDark)
                        .lineLimit(1)

                    Text("\(rec.recipe.ingredients.count) ingredients · \(rec.recipe.cookTimeMinutes) min")
                        .font(.custom("Poppins-Regular", size: 13))
                        .foregroundStyle(Color.resvoryGray)

                    HStack(spacing: 8) {
                        // Percentage badge
                        Text("\(Int(rec.matchPercentage * 100))%")
                            .font(.custom("Poppins-SemiBold", size: 12))
                            .foregroundStyle(rec.matchPercentage == 1.0 ? Color.resvoryGreen : Color.resvoryAmber)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background(
                                rec.matchPercentage == 1.0
                                ? Color.resvoryGreen.opacity(0.1)
                                : Color.resvoryAmber.opacity(0.1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        if !rec.missingIngredients.isEmpty {
                            Text("\(rec.missingIngredients.count) missing")
                                .font(.custom("Poppins-Regular", size: 12))
                                .foregroundStyle(Color.resvoryGray)
                        }
                    }
                }

                Spacer()
            }
            .padding(.leading, 10)
            .padding(.trailing, 14)
            .padding(.vertical, 14)
        }
        .background(Color.resvoryCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    // MARK: - Gradient Image

    @ViewBuilder
    private func recipeGradientImage(_ rec: RecommendationReducer.RecipeRecommendation) -> some View {
        let gradientColors: [Color] = rec.matchPercentage == 1.0
            ? [Color.resvoryGreen.opacity(0.7), Color.resvoryGreen]
            : [Color.resvoryOrange.opacity(0.8), Color.resvoryGold]

        ZStack {
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            if let photoData = rec.recipe.photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: rec.recipe.iconName ?? "fork.knife")
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
