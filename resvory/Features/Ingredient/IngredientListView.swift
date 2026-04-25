import SwiftUI
import ComposableArchitecture

struct IngredientListView: View {
    @Bindable var store: StoreOf<IngredientReducer>

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Ingredients")
                        .font(.custom("Playfair Display", size: 32).weight(.bold))
                        .foregroundStyle(Color.resvoryDark)
                    Spacer()
                    Button {
                        store.send(.addIngredientTapped)
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.resvoryOrange)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                // Search bar
                SearchBarView(
                    text: $store.searchText.sending(\.searchTextChanged),
                    placeholder: "Search ingredients..."
                )
                .padding(.horizontal, 20)
                .padding(.top, 12)

                if store.filteredIngredients.isEmpty {
                    Spacer()
                    EmptyStateView(
                        icon: "leaf",
                        title: "No Ingredients Yet",
                        message: "Tap + to add your first ingredient"
                    )
                    Spacer()
                } else {
                    List {
                        let grouped = groupedIngredients(store.filteredIngredients)
                        ForEach(grouped, id: \.category) { group in
                            Section {
                                ForEach(group.items, id: \.persistentModelID) { ingredient in
                                    IngredientRowView(ingredient: ingredient)
                                        .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                                        .listRowSeparator(.hidden)
                                        .listRowBackground(Color.clear)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            store.send(.ingredientTapped(ingredient))
                                        }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                            Button(role: .destructive) {
                                                store.send(.deleteIngredient(ingredient))
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            } header: {
                                Text((group.category.isEmpty ? "OTHER" : group.category).uppercased())
                                    .font(.custom("Poppins-SemiBold", size: 12))
                                    .foregroundStyle(Color.resvoryGray)
                                    .tracking(1)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.resvoryBackground)
            .navigationBarHidden(true)
            .onAppear { store.send(.onAppear) }
            .navigationDestination(
                item: $store.scope(state: \.destination?.addEdit, action: \.destination.addEdit)
            ) { formStore in
                IngredientFormView(store: formStore)
            }
            .alert(
                "Delete Ingredient?",
                isPresented: Binding(
                    get: { store.usageWarning != nil },
                    set: { if !$0 { store.send(.deleteCancelled) } }
                )
            ) {
                Button("Cancel", role: .cancel) { store.send(.deleteCancelled) }
                if let warning = store.usageWarning {
                    Button("Delete Anyway", role: .destructive) {
                        store.send(.deleteConfirmed(warning.ingredient))
                    }
                }
            } message: {
                if let warning = store.usageWarning {
                    Text("This ingredient is used by \(warning.usedByRecipes.count) recipe(s). Deleting it may affect those recipes.")
                }
            }
        }
    }

    private struct IngredientGroup {
        let category: String
        let items: [Ingredient]
    }

    private func groupedIngredients(_ ingredients: [Ingredient]) -> [IngredientGroup] {
        let dict = Dictionary(grouping: ingredients) { $0.category }
        return dict.keys.sorted().map { IngredientGroup(category: $0, items: dict[$0] ?? []) }
    }
}

// MARK: - Ingredient Row

struct IngredientRowView: View {
    let ingredient: Ingredient

    var body: some View {
        HStack(spacing: 14) {
            Text(emojiForCategory(ingredient.category))
                .font(.system(size: 22))
                .frame(width: 44, height: 44)
                .background(bgColorForCategory(ingredient.category))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(ingredient.name)
                    .font(.custom("Poppins-SemiBold", size: 15))
                    .foregroundStyle(Color.resvoryDark)
                Text("Default: \(ingredient.defaultUnit) · Expires: \(ingredient.expiryDurationDays) days")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.resvoryGray.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.resvoryCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
    }

    private func emojiForCategory(_ category: String) -> String {
        DefaultIngredients.emoji(for: category)
    }

    private func bgColorForCategory(_ category: String) -> Color {
        let c = DefaultIngredients.bgColorHex(for: category)
        return Color(red: c.r, green: c.g, blue: c.b)
    }
}
