import ComposableArchitecture
import Foundation
import SwiftData

@Reducer
struct RecipeDetailReducer {
    @ObservableState
    struct State: Equatable {
        var recipe: Recipe
        var showDeleteConfirmation: Bool = false
        @Presents var destination: Destination.State?

        init(recipe: Recipe) {
            self.recipe = recipe
        }
    }

    enum Action: Equatable, Sendable {
        case editTapped
        case deleteTapped
        case deleteConfirmed
        case deleteCancelled
        case deleteSucceeded
        case deleteFailed(String)
        case shareTapped
        case destination(PresentationAction<Destination.Action>)
        case delegate(Delegate)

        enum Delegate: Equatable, Sendable {
            case shareRecipe(Recipe)
            case recipeDeleted
            case recipeUpdated
        }
    }

    @Reducer(state: .equatable, action: .equatable)
    enum Destination {
        case editForm(RecipeFormReducer)
        case share(RecipeShareReducer)
    }

    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.dismiss) var dismiss

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .editTapped:
                let recipe = state.recipe
                var formState = RecipeFormReducer.State()
                formState.isEditing = true
                formState.existingRecipeId = recipe.persistentModelID
                formState.name = recipe.name
                formState.description = recipe.recipeDescription
                formState.category = recipe.category
                formState.difficulty = recipe.difficulty
                formState.cookTimeMinutes = recipe.cookTimeMinutes
                formState.servings = recipe.servings
                if let photoData = recipe.photoData {
                    formState.imageSource = .photo(photoData)
                } else if let iconName = recipe.iconName {
                    formState.imageSource = .icon(iconName)
                }
                for ri in recipe.ingredients {
                    let sectionName = (ri.section ?? "").isEmpty ? RecipeFormReducer.State.defaultSection : ri.section!
                    formState.ingredients.append(RecipeIngredientRow(
                        name: ri.ingredient?.name ?? "",
                        quantity: ri.quantity,
                        unit: ri.unit,
                        category: ri.ingredient?.category ?? "",
                        section: sectionName
                    ))
                }
                // Collect unique sections preserving order
                var seenSections = Set<String>()
                var sections: [String] = []
                for ri in recipe.ingredients {
                    let sec = (ri.section ?? "").isEmpty ? RecipeFormReducer.State.defaultSection : ri.section!
                    if !seenSections.contains(sec) {
                        seenSections.insert(sec)
                        sections.append(sec)
                    }
                }
                // Ensure at least the default section exists
                if sections.isEmpty {
                    sections = [RecipeFormReducer.State.defaultSection]
                }
                formState.ingredientSections = sections
                for step in recipe.steps.sorted(by: { $0.orderIndex < $1.orderIndex }) {
                    formState.steps.append(RecipeStepRow(instruction: step.instruction))
                }
                state.destination = .editForm(formState)
                return .none

            case .deleteTapped:
                state.showDeleteConfirmation = true
                return .none

            case .deleteConfirmed:
                state.showDeleteConfirmation = false
                return .send(.delegate(.recipeDeleted))

            case .deleteCancelled:
                state.showDeleteConfirmation = false
                return .none

            case .deleteSucceeded:
                return .none

            case .deleteFailed:
                return .none

            case .shareTapped:
                state.destination = .share(RecipeShareReducer.State(recipe: state.recipe))
                return .none

            case .destination(.presented(.editForm(.saveSucceeded))):
                state.destination = nil
                return .send(.delegate(.recipeUpdated))

            case .destination:
                return .none

            case .delegate:
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
    }
}
