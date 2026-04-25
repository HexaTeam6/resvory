import SwiftUI
import ComposableArchitecture

struct RecipeShareView: View {
    @Bindable var store: StoreOf<RecipeShareReducer>
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header: X button + "Preview" centered
            ZStack {
                Text("Preview")
                    .font(.custom("Poppins-SemiBold", size: 17))
                    .foregroundStyle(.white)

                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.15))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 16)

            // Format pills
            HStack(spacing: 12) {
                ForEach(ShareFormat.allCases, id: \.self) { format in
                    Button { store.send(.formatSelected(format)) } label: {
                        Text(format == .story ? "Story 9:16" : "Post 1:1")
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundStyle(store.selectedFormat == format ? .white : Color.resvoryGray)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(
                                store.selectedFormat == format
                                ? Color.resvoryOrange
                                : Color.white.opacity(0.1)
                            )
                            .clipShape(Capsule())
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)

            // Preview card
            if store.isGenerating {
                Spacer()
                ProgressView()
                    .tint(.white)
                Spacer()
            } else {
                ScrollView {
                    recipePreviewCard
                        .padding(.horizontal, 40)
                        .padding(.top, 8)
                }
            }

            Spacer(minLength: 16)

            // Share button
            Button { store.send(.shareTapped) } label: {
                HStack(spacing: 10) {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share to Instagram")
                }
                .font(.custom("Poppins-SemiBold", size: 16))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.resvoryOrange)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(Color.resvoryDark.ignoresSafeArea())
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { store.send(.generateImage) }
        .sheet(isPresented: Binding(
            get: { store.showShareSheet },
            set: { if !$0 { store.send(.shareCompleted) } }
        )) {
            if let data = store.generatedImage, let image = UIImage(data: data) {
                ShareSheet(items: [image])
            }
        }
    }

    // MARK: - Recipe Preview Card

    private var recipePreviewCard: some View {
        let recipe = store.recipe
        let isStory = store.selectedFormat == .story

        return VStack(alignment: .leading, spacing: 12) {
            // Recipe name
            Text(recipe.name)
                .font(.custom("Playfair Display", size: 28).weight(.bold))
                .foregroundStyle(.white)

            if !recipe.recipeDescription.isEmpty {
                Text(recipe.recipeDescription)
                    .font(.custom("Poppins-Regular", size: 14))
                    .foregroundStyle(.white.opacity(0.8))
            }

            // Image area
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.white.opacity(0.15))

                if let photoData = recipe.photoData, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    Image(systemName: recipe.iconName ?? "fork.knife")
                        .font(.system(size: 36))
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .frame(height: isStory ? 160 : 140)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            // Ingredients
            VStack(alignment: .leading, spacing: 4) {
                Text("Ingredients")
                    .font(.custom("Poppins-SemiBold", size: 14))
                    .foregroundStyle(.white)

                let ingredientText = recipe.ingredients.compactMap { ri in
                    guard let ing = ri.ingredient else { return nil }
                    return "\(ing.name) \(formattedQty(ri.quantity))\(ing.defaultUnit)"
                }.joined(separator: " · ")

                Text(ingredientText.isEmpty ? "No ingredients" : ingredientText)
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(3)
            }

            // Steps
            VStack(alignment: .leading, spacing: 4) {
                Text("Steps")
                    .font(.custom("Poppins-SemiBold", size: 14))
                    .foregroundStyle(.white)

                let stepsText = recipe.steps.enumerated().map { idx, step in
                    "\(idx + 1). \(step.instruction)"
                }.joined(separator: " ")

                Text(stepsText.isEmpty ? "No steps" : stepsText)
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(3)
            }

            Spacer(minLength: 12)

            // Branding
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(.white.opacity(0.3))
                    .frame(width: 20, height: 20)
                Text("Resvory")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: isStory ? 500 : 350)
        .background(
            LinearGradient(
                colors: [
                    Color.resvoryOrange,
                    Color.resvoryOrange.opacity(0.85),
                    Color.resvoryGold.opacity(0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func formattedQty(_ value: Double) -> String {
        formatQty(value)
    }
}

// MARK: - UIKit Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
