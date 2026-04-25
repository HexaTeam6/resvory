import ComposableArchitecture
import Foundation
import SwiftData

@Reducer
struct RecipeShareReducer {
    @ObservableState
    struct State: Equatable {
        var recipe: Recipe
        var selectedFormat: ShareFormat = .story
        var generatedImage: Data?
        var isGenerating: Bool = false
        var showShareSheet: Bool = false
    }

    enum Action: Equatable, Sendable {
        case formatSelected(ShareFormat)
        case generateImage
        case imageGenerated(Data)
        case generateFailed(String)
        case shareTapped
        case shareCompleted
    }

    @Dependency(\.imageRenderClient) var imageRenderClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .formatSelected(format):
                state.selectedFormat = format
                state.generatedImage = nil
                return .send(.generateImage)

            case .generateImage:
                state.isGenerating = true
                let recipe = state.recipe
                let format = state.selectedFormat
                return .run { send in
                    let data = try await imageRenderClient.renderRecipeImage(recipe, format)
                    await send(.imageGenerated(data))
                } catch: { error, send in
                    await send(.generateFailed(error.localizedDescription))
                }

            case let .imageGenerated(data):
                state.isGenerating = false
                state.generatedImage = data
                return .none

            case .generateFailed:
                state.isGenerating = false
                return .none

            case .shareTapped:
                state.showShareSheet = true
                return .none

            case .shareCompleted:
                state.showShareSheet = false
                return .none
            }
        }
    }
}
