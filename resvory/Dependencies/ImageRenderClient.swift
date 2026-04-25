import Foundation
import SwiftUI
import ComposableArchitecture

enum ShareFormat: String, CaseIterable, Equatable {
    case story  // 9:16
    case post   // 1:1

    var size: CGSize {
        switch self {
        case .story: return CGSize(width: 1080, height: 1920)
        case .post: return CGSize(width: 1080, height: 1080)
        }
    }
}

struct ImageRenderClient {
    var renderRecipeImage: @Sendable (Recipe, ShareFormat) async throws -> Data
}

extension ImageRenderClient: DependencyKey {
    static let liveValue = ImageRenderClient(
        renderRecipeImage: { recipe, format in
            let size = format.size
            let data = await MainActor.run {
                let renderer = ImageRenderer(
                    content: RecipeShareCard(recipe: recipe, format: format)
                        .frame(width: size.width, height: size.height)
                )
                renderer.scale = 1.0
                guard let uiImage = renderer.uiImage,
                      let jpegData = uiImage.jpegData(compressionQuality: 0.9)
                else { return nil as Data? }
                return jpegData
            }
            guard let data else { throw ImageRenderError.renderFailed }
            return data
        }
    )

    static let testValue = ImageRenderClient(
        renderRecipeImage: unimplemented("\(Self.self).renderRecipeImage")
    )
}

enum ImageRenderError: Error, LocalizedError {
    case renderFailed
    var errorDescription: String? { "Gagal membuat gambar resep" }
}

extension DependencyValues {
    var imageRenderClient: ImageRenderClient {
        get { self[ImageRenderClient.self] }
        set { self[ImageRenderClient.self] = newValue }
    }
}

// MARK: - Share Card (used by ImageRenderer)

struct RecipeShareCard: View {
    let recipe: Recipe
    let format: ShareFormat

    private var isStory: Bool { format == .story }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Recipe name
            Text(recipe.name)
                .font(.system(size: 56, weight: .bold, design: .serif))
                .foregroundStyle(.white)

            if !recipe.recipeDescription.isEmpty {
                Text(recipe.recipeDescription)
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.8))
            }

            // Image area
            ZStack {
                RoundedRectangle(cornerRadius: 32)
                    .fill(.white.opacity(0.15))

                if let photoData = recipe.photoData, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .clipShape(RoundedRectangle(cornerRadius: 32))
                } else {
                    Image(systemName: recipe.iconName ?? "fork.knife")
                        .font(.system(size: 72))
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .frame(height: isStory ? 320 : 280)
            .clipShape(RoundedRectangle(cornerRadius: 32))

            // Stats
            HStack(spacing: 24) {
                Label("\(recipe.cookTimeMinutes) min", systemImage: "clock")
                Label("\(recipe.servings) servings", systemImage: "person.2")
                Label("\(recipe.ingredients.count) items", systemImage: "leaf")
            }
            .font(.system(size: 24))
            .foregroundStyle(.white.opacity(0.8))
            .padding(.top, 4)

            // Ingredients
            VStack(alignment: .leading, spacing: 8) {
                Text("Ingredients")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)

                let ingredientText = recipe.ingredients.compactMap { ri in
                    guard let ing = ri.ingredient else { return nil as String? }
                    return "\(ing.name) \(formatQty(ri.quantity)) \(ri.unit)"
                }.joined(separator: " · ")

                Text(ingredientText.isEmpty ? "No ingredients" : ingredientText)
                    .font(.system(size: 24))
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(4)
            }

            // Steps
            VStack(alignment: .leading, spacing: 8) {
                Text("Steps")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)

                let stepsText = recipe.steps.sorted(by: { $0.orderIndex < $1.orderIndex }).enumerated().map { idx, step in
                    "\(idx + 1). \(step.instruction)"
                }.joined(separator: " ")

                Text(stepsText.isEmpty ? "No steps" : stepsText)
                    .font(.system(size: 24))
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(4)
            }

            Spacer(minLength: 24)

            // Branding
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.white.opacity(0.3))
                    .frame(width: 40, height: 40)
                Text("Resvory")
                    .font(.system(size: 24))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 107/255, blue: 53/255),       // resvoryOrange
                    Color(red: 1.0, green: 107/255, blue: 53/255).opacity(0.85),
                    Color(red: 244/255, green: 162/255, blue: 97/255).opacity(0.7) // resvoryGold
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}
