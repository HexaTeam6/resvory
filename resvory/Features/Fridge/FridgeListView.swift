import SwiftUI
import ComposableArchitecture

struct FridgeListView: View {
    @Bindable var store: StoreOf<FridgeReducer>
    @State private var showReduceAlert = false
    @State private var reduceAmountText = ""
    @State private var selectedItem: FridgeItem?

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("My Fridge")
                        .font(.custom("Playfair Display", size: 32).weight(.bold))
                        .foregroundStyle(Color.resvoryDark)
                    Spacer()
                    Button { store.send(.addFridgeItemTapped) } label: {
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

                if store.fridgeItems.isEmpty {
                    Spacer()
                    EmptyStateView(
                        icon: "refrigerator",
                        title: "Fridge is Empty",
                        message: "Tap + to add items to your fridge"
                    )
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(store.groupedItems, id: \.category) { group in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text((group.category.isEmpty ? "OTHER" : group.category).uppercased())
                                        .font(.custom("Poppins-SemiBold", size: 12))
                                        .foregroundStyle(Color.resvoryGray)
                                        .tracking(1)
                                        .padding(.top, 8)

                                    ForEach(group.items, id: \.persistentModelID) { item in
                                        fridgeItemCard(item)
                                    }
                                }
                            }

                            // "What Can I Cook?" button
                            GradientButton("What Can I Cook?", icon: "lightbulb.fill") {
                                store.send(.whatCanICookTapped)
                            }
                            .padding(.top, 12)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 16)
                    }
                }
            }
            .background(Color.resvoryBackground)
            .navigationBarHidden(true)
            .onAppear { store.send(.onAppear) }
            .alert("Reduce Quantity", isPresented: $showReduceAlert) {
                TextField("Amount", text: $reduceAmountText)
                    .keyboardType(.decimalPad)
                Button("Cancel", role: .cancel) {
                    selectedItem = nil
                }
                Button("Reduce") {
                    if let item = selectedItem,
                       let amount = Double(reduceAmountText), amount > 0 {
                        store.send(.reduceQuantityConfirmed(item, amount))
                    }
                    selectedItem = nil
                }
            } message: {
                if let item = selectedItem {
                    Text("Current: \(formatQty(item.quantity)) \(item.ingredient?.defaultUnit ?? ""). How much to reduce?")
                }
            }
            .navigationDestination(
                item: $store.scope(state: \.destination?.addItem, action: \.destination.addItem)
            ) { addStore in
                AddFridgeItemView(store: addStore)
            }
            .navigationDestination(
                item: $store.scope(state: \.destination?.recommendations, action: \.destination.recommendations)
            ) { recStore in
                RecommendationListView(store: recStore)
            }
        }
    }

    @ViewBuilder
    private func fridgeItemCard(_ item: FridgeItem) -> some View {
        HStack(spacing: 0) {
            // Left border indicator
            if item.isExpired || item.isExpiringSoon {
                RoundedRectangle(cornerRadius: 2)
                    .fill(item.isExpired ? Color.resvoryRed : Color.resvoryOrange)
                    .frame(width: 4)
                    .padding(.vertical, 8)
            }

            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(item.ingredient?.name ?? "Unknown")
                            .font(.custom("Poppins-SemiBold", size: 15))
                            .foregroundStyle(Color.resvoryDark)

                        if item.isExpired {
                            Text("Expired")
                                .font(.custom("Poppins-SemiBold", size: 10))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.resvoryRed)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        } else if item.isExpiringSoon {
                            Text("Expiring soon")
                                .font(.custom("Poppins-SemiBold", size: 10))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.resvoryAmber)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }

                    Text("\(formatQty(item.quantity)) \(item.ingredient?.defaultUnit ?? "") · Bought: \(dateFormatter.string(from: item.purchaseDate)) · \(item.isExpired ? "Expired" : "Expires"): \(dateFormatter.string(from: item.expiryDate))")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundStyle(Color.resvoryGray)
                        .lineLimit(1)
                }

                Spacer()

                // Decrement quantity button (minus icon)
                Button {
                    selectedItem = item
                    reduceAmountText = ""
                    showReduceAlert = true
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.resvoryOrange)
                        .frame(width: 36, height: 36)
                        .background(Color.resvoryOrange.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Delete button (trash icon)
                Button {
                    store.send(.deleteFridgeItem(item))
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(item.isExpired ? Color.resvoryRed : Color.resvoryGray)
                        .frame(width: 36, height: 36)
                        .background(Color.resvorySearchBg)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .background(cardBgColor(item))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
    }

    private func cardBgColor(_ item: FridgeItem) -> Color {
        if item.isExpired {
            return Color(red: 255/255, green: 245/255, blue: 245/255)
        }
        if item.isExpiringSoon {
            return Color(red: 255/255, green: 248/255, blue: 240/255)
        }
        return Color.resvoryCardBackground
    }
}
