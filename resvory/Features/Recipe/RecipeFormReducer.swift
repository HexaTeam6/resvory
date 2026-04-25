import ComposableArchitecture
import Foundation
import SwiftData

// MARK: - Form Row Types

struct RecipeIngredientRow: Equatable, Identifiable, Sendable {
    let id: UUID
    var name: String
    var quantity: Double
    var unit: String
    var category: String
    var section: String

    init(id: UUID = UUID(), name: String = "", quantity: Double = 0, unit: String = "", category: String = "", section: String = "") {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.category = category
        self.section = section
    }
}

struct RecipeStepRow: Equatable, Identifiable, Sendable {
    let id: UUID
    var instruction: String

    init(id: UUID = UUID(), instruction: String = "") {
        self.id = id
        self.instruction = instruction
    }
}

// MARK: - Image Source

enum RecipeImageSource: Equatable, Sendable {
    case none
    case photo(Data)
    case icon(String)
}

// MARK: - Ingredient Row Action

enum IngredientRowAction: Equatable, Sendable {
    case setName(String)
    case setQuantity(Double)
    case setUnit(String)
}

// MARK: - RecipeFormReducer

@Reducer
struct RecipeFormReducer {
    @ObservableState
    struct State: Equatable {
        var name: String = ""
        var description: String = ""
        var category: String = ""
        var difficulty: String = "Easy"
        var cookTimeMinutes: Int = 0
        var servings: Int = 1
        var imageSource: RecipeImageSource = .none
        var ingredients: IdentifiedArrayOf<RecipeIngredientRow> = []
        var steps: IdentifiedArrayOf<RecipeStepRow> = []
        var validationErrors: [String] = []
        var fieldErrors: Dictionary<String, String> = Dictionary<String, String>() // key: field name, value: error message
        var isEditing: Bool = false
        var existingRecipeId: PersistentIdentifier?
        var showImagePicker: Bool = false

        // Ingredient picker
        var showIngredientPicker: Bool = false
        var availableIngredients: [Ingredient] = []
        var selectedIngredientIds: Set<String> = [] // using ingredient name as key
        var ingredientSearchText: String = ""
        @Presents var createIngredientForm: IngredientFormReducer.State?
        var pendingAutoSelectNewIngredient: Bool = false

        // Ingredient sections
        var ingredientSections: [String] = ["Main Ingredients"]
        var showAddSectionSheet: Bool = false
        var newSectionName: String = ""
        var activePickerSection: String = ""
        var collapsedSections: Set<String> = []
        var showDeleteSectionConfirmation: Bool = false
        var sectionToDelete: String?

        /// Default section name used when creating a new recipe
        static let defaultSection = "Main Ingredients"

        /// Suggested section names for quick-pick
        static let sectionSuggestions = [
            "Main Ingredients", "Bumbu Basah", "Bumbu Kering", "Bumbu Halus",
            "Bumbu Tumis", "Saus", "Topping", "Pelengkap", "Adonan"
        ]

        var filteredAvailableIngredients: [Ingredient] {
            if ingredientSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return availableIngredients
            }
            let query = ingredientSearchText.lowercased()
            return availableIngredients.filter { $0.name.lowercased().contains(query) }
        }
    }

    enum Action: Equatable, Sendable {
        case setName(String)
        case setDescription(String)
        case setCategory(String)
        case setDifficulty(String)
        case setCookTime(Int)
        case setServings(Int)
        case imageAreaTapped
        case photoSelected(Data)
        case iconSelected(String)
        case removeImage
        case addIngredientRow
        case removeIngredientRow(id: RecipeIngredientRow.ID)
        case updateIngredientRow(id: RecipeIngredientRow.ID, IngredientRowAction)
        case addStep
        case removeStep(id: RecipeStepRow.ID)
        case updateStep(id: RecipeStepRow.ID, String)
        case moveStep(from: IndexSet, to: Int)
        case saveTapped
        case saveSucceeded
        case saveFailed(String)

        // Ingredient picker
        case openIngredientPicker
        case ingredientsLoaded([Ingredient])
        case toggleIngredientSelection(Ingredient)
        case ingredientSearchChanged(String)
        case confirmIngredientSelection
        case dismissIngredientPicker
        case createNewIngredientTapped
        case createIngredientForm(PresentationAction<IngredientFormReducer.Action>)

        // Section management
        case addSectionTapped
        case dismissAddSection
        case setNewSectionName(String)
        case confirmAddSection
        case removeSection(String)
        case openIngredientPickerForSection(String)
        case removeIngredientFromSection(id: RecipeIngredientRow.ID, section: String)
        case toggleSectionCollapse(String)
        case deleteSectionTapped(String)
        case confirmDeleteSection
        case cancelDeleteSection
    }

    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.dismiss) var dismiss

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .setName(name):
                state.name = name
                state.validationErrors.removeAll()
                state.fieldErrors.removeValue(forKey: "name")
                return .none

            case let .setDescription(description):
                state.description = description
                return .none

            case let .setCategory(category):
                state.category = category
                return .none

            case let .setDifficulty(difficulty):
                state.difficulty = difficulty
                return .none

            case let .setCookTime(minutes):
                state.cookTimeMinutes = minutes
                state.fieldErrors.removeValue(forKey: "cookTime")
                return .none

            case let .setServings(servings):
                state.servings = max(1, servings)
                state.fieldErrors.removeValue(forKey: "servings")
                return .none

            case .imageAreaTapped:
                state.showImagePicker = true
                return .none

            case let .photoSelected(data):
                state.imageSource = .photo(data)
                state.showImagePicker = false
                return .none

            case let .iconSelected(iconName):
                state.imageSource = .icon(iconName)
                state.showImagePicker = false
                return .none

            case .removeImage:
                state.imageSource = .none
                return .none

            case .addIngredientRow:
                state.ingredients.append(RecipeIngredientRow())
                state.validationErrors.removeAll()
                state.fieldErrors.removeValue(forKey: "ingredients")
                return .none

            case let .removeIngredientRow(id):
                state.ingredients.remove(id: id)
                return .none

            case let .updateIngredientRow(id, rowAction):
                switch rowAction {
                case let .setName(name):
                    state.ingredients[id: id]?.name = name
                case let .setQuantity(quantity):
                    state.ingredients[id: id]?.quantity = quantity
                case let .setUnit(unit):
                    state.ingredients[id: id]?.unit = unit
                }
                return .none

            // Ingredient picker
            case .openIngredientPicker:
                // If sections exist but no active section set, use the first section
                if !state.ingredientSections.isEmpty && state.activePickerSection.isEmpty {
                    state.activePickerSection = state.ingredientSections[0]
                }
                state.showIngredientPicker = true
                state.ingredientSearchText = ""
                // Pre-select ingredients already in the active section (or all if no sections)
                if state.ingredientSections.isEmpty {
                    state.selectedIngredientIds = Set(state.ingredients.map(\.name))
                } else {
                    let sectionIngredientNames = Set(state.ingredients.filter { $0.section == state.activePickerSection }.map(\.name))
                    state.selectedIngredientIds = sectionIngredientNames
                }
                return .run { send in
                    let ingredients = try await databaseClient.fetchIngredients()
                    await send(.ingredientsLoaded(ingredients))
                }

            case let .ingredientsLoaded(ingredients):
                if state.pendingAutoSelectNewIngredient {
                    // Auto-select only the newly added ingredient(s)
                    let oldNames = Set(state.availableIngredients.map(\.name))
                    for ing in ingredients where !oldNames.contains(ing.name) {
                        state.selectedIngredientIds.insert(ing.name)
                    }
                    state.pendingAutoSelectNewIngredient = false
                }
                state.availableIngredients = ingredients
                return .none

            case let .toggleIngredientSelection(ingredient):
                if state.selectedIngredientIds.contains(ingredient.name) {
                    state.selectedIngredientIds.remove(ingredient.name)
                } else {
                    state.selectedIngredientIds.insert(ingredient.name)
                }
                return .none

            case let .ingredientSearchChanged(text):
                state.ingredientSearchText = text
                return .none

            case .confirmIngredientSelection:
                let activeSection = state.activePickerSection
                // Add newly selected ingredients that aren't already in this section
                let existingNamesInSection = Set(state.ingredients.filter { $0.section == activeSection }.map(\.name))
                for ingredient in state.availableIngredients {
                    if state.selectedIngredientIds.contains(ingredient.name) && !existingNamesInSection.contains(ingredient.name) {
                        state.ingredients.append(RecipeIngredientRow(
                            name: ingredient.name,
                            quantity: 0,
                            unit: ingredient.defaultUnit,
                            category: ingredient.category,
                            section: activeSection
                        ))
                    }
                }
                // Remove deselected ingredients from this section only
                let toRemove = state.ingredients.filter { $0.section == activeSection && !state.selectedIngredientIds.contains($0.name) }
                for row in toRemove {
                    state.ingredients.remove(id: row.id)
                }
                state.showIngredientPicker = false
                state.validationErrors.removeAll()
                state.fieldErrors.removeValue(forKey: "ingredients")
                return .none

            case .dismissIngredientPicker:
                state.showIngredientPicker = false
                return .none

            case .createNewIngredientTapped:
                state.createIngredientForm = IngredientFormReducer.State()
                return .none

            case .createIngredientForm(.presented(.saveSucceeded)):
                state.pendingAutoSelectNewIngredient = true
                // Reload ingredients and auto-select the new one
                return .run { send in
                    let ingredients = try await databaseClient.fetchIngredients()
                    await send(.ingredientsLoaded(ingredients))
                }

            case .createIngredientForm(.dismiss):
                // Child dismissed itself via @Dependency(\.dismiss)
                return .none

            case .createIngredientForm:
                return .none

            // Section management
            case .addSectionTapped:
                state.showAddSectionSheet = true
                state.newSectionName = ""
                return .none

            case .dismissAddSection:
                state.showAddSectionSheet = false
                state.newSectionName = ""
                return .none

            case let .setNewSectionName(name):
                state.newSectionName = name
                return .none

            case .confirmAddSection:
                let trimmed = state.newSectionName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return .none }
                if !state.ingredientSections.contains(trimmed) {
                    state.ingredientSections.append(trimmed)
                }
                state.showAddSectionSheet = false
                state.newSectionName = ""
                return .none

            case let .removeSection(section):
                state.ingredientSections.removeAll { $0 == section }
                // Remove all ingredients in this section
                let toRemove = state.ingredients.filter { $0.section == section }
                for row in toRemove {
                    state.ingredients.remove(id: row.id)
                }
                return .none

            case let .openIngredientPickerForSection(section):
                state.activePickerSection = section
                state.showIngredientPicker = true
                state.ingredientSearchText = ""
                // Pre-select ingredients already in this section
                let sectionIngredientNames = Set(state.ingredients.filter { $0.section == section }.map(\.name))
                state.selectedIngredientIds = sectionIngredientNames
                return .run { send in
                    let ingredients = try await databaseClient.fetchIngredients()
                    await send(.ingredientsLoaded(ingredients))
                }

            case let .removeIngredientFromSection(id, _):
                state.ingredients.remove(id: id)
                return .none

            case let .toggleSectionCollapse(section):
                if state.collapsedSections.contains(section) {
                    state.collapsedSections.remove(section)
                } else {
                    state.collapsedSections.insert(section)
                }
                return .none

            case let .deleteSectionTapped(section):
                state.sectionToDelete = section
                state.showDeleteSectionConfirmation = true
                return .none

            case .confirmDeleteSection:
                if let section = state.sectionToDelete {
                    state.ingredientSections.removeAll { $0 == section }
                    let toRemove = state.ingredients.filter { $0.section == section }
                    for row in toRemove {
                        state.ingredients.remove(id: row.id)
                    }
                    state.collapsedSections.remove(section)
                }
                state.showDeleteSectionConfirmation = false
                state.sectionToDelete = nil
                return .none

            case .cancelDeleteSection:
                state.showDeleteSectionConfirmation = false
                state.sectionToDelete = nil
                return .none

            case .addStep:
                state.steps.append(RecipeStepRow())
                state.validationErrors.removeAll()
                state.fieldErrors.removeValue(forKey: "steps")
                return .none

            case let .removeStep(id):
                state.steps.remove(id: id)
                return .none

            case let .updateStep(id, instruction):
                state.steps[id: id]?.instruction = instruction
                return .none

            case let .moveStep(from, to):
                var array = state.steps.elements
                array.move(fromOffsets: from, toOffset: to)
                state.steps = IdentifiedArrayOf(uniqueElements: array)
                return .none

            case .saveTapped:
                state.fieldErrors = [:]
                state.validationErrors = []
                let trimmedName = state.name.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmedName.isEmpty {
                    state.fieldErrors["name"] = "Nama resep wajib diisi"
                }
                if state.cookTimeMinutes <= 0 {
                    state.fieldErrors["cookTime"] = "Waktu masak harus lebih dari 0 menit"
                }
                if state.servings <= 0 {
                    state.fieldErrors["servings"] = "Jumlah porsi harus lebih dari 0"
                }
                if state.ingredients.isEmpty {
                    state.fieldErrors["ingredients"] = "Minimal 1 bahan harus ditambahkan"
                }
                if state.steps.isEmpty {
                    state.fieldErrors["steps"] = "Minimal 1 langkah harus ditambahkan"
                }

                if !state.fieldErrors.isEmpty {
                    return .none
                }

                let name = trimmedName
                let description = state.description
                let category = state.category
                let difficulty = state.difficulty
                let cookTime = state.cookTimeMinutes
                let servings = state.servings
                let imageSource = state.imageSource
                let ingredients = state.ingredients
                let steps = state.steps
                let isEditing = state.isEditing
                let existingId = state.existingRecipeId

                return .run { [databaseClient] send in
                    // Fetch all existing ingredients to reuse them
                    let existingIngredients = try await databaseClient.fetchIngredients()
                    let ingredientsByName = Dictionary(
                        existingIngredients.map { ($0.name.lowercased(), $0) },
                        uniquingKeysWith: { first, _ in first }
                    )

                    if isEditing, let recipeId = existingId {
                        // Update existing recipe
                        guard let recipe = try await databaseClient.fetchRecipeById(recipeId) else {
                            await send(.saveFailed("Resep tidak ditemukan"))
                            return
                        }

                        await MainActor.run {
                            recipe.name = name
                            recipe.recipeDescription = description
                            recipe.category = category
                            recipe.difficulty = difficulty
                            recipe.cookTimeMinutes = cookTime
                            recipe.servings = servings
                            recipe.updatedAt = .now

                            switch imageSource {
                            case .none:
                                recipe.photoData = nil
                                recipe.iconName = nil
                            case let .photo(data):
                                recipe.photoData = data
                                recipe.iconName = nil
                            case let .icon(iconName):
                                recipe.iconName = iconName
                                recipe.photoData = nil
                            }
                        }

                        // Delete old ingredients and steps from context
                        try await databaseClient.deleteRecipeIngredients(recipe)
                        try await databaseClient.deleteRecipeSteps(recipe)

                        // Add updated ingredients on MainActor
                        await MainActor.run {
                            for row in ingredients {
                                let ingredient = ingredientsByName[row.name.lowercased()]
                                    ?? Ingredient(name: row.name, defaultUnit: row.unit, expiryDurationDays: 7)
                                let recipeIngredient = RecipeIngredient(
                                    quantity: row.quantity,
                                    unit: row.unit,
                                    section: row.section,
                                    ingredient: ingredient
                                )
                                recipe.ingredients.append(recipeIngredient)
                            }

                            for (index, stepRow) in steps.enumerated() {
                                let step = RecipeStep(orderIndex: index, instruction: stepRow.instruction)
                                recipe.steps.append(step)
                            }
                        }

                        try await databaseClient.updateRecipe(recipe)
                        await send(.saveSucceeded)
                    } else {
                        // Create new recipe
                        let recipe = await MainActor.run {
                            Recipe(
                                name: name,
                                recipeDescription: description,
                                category: category,
                                difficulty: difficulty,
                                cookTimeMinutes: cookTime,
                                servings: servings
                            )
                        }

                        await MainActor.run {
                            switch imageSource {
                            case .none:
                                break
                            case let .photo(data):
                                recipe.photoData = data
                            case let .icon(iconName):
                                recipe.iconName = iconName
                            }

                            for row in ingredients {
                                let ingredient = ingredientsByName[row.name.lowercased()]
                                    ?? Ingredient(name: row.name, defaultUnit: row.unit, expiryDurationDays: 7)
                                let ri = RecipeIngredient(
                                    quantity: row.quantity,
                                    unit: row.unit,
                                    section: row.section,
                                    ingredient: ingredient
                                )
                                recipe.ingredients.append(ri)
                            }

                            for (index, stepRow) in steps.enumerated() {
                                let step = RecipeStep(orderIndex: index, instruction: stepRow.instruction)
                                recipe.steps.append(step)
                            }
                        }

                        try await databaseClient.saveRecipe(recipe)
                        await send(.saveSucceeded)
                    }
                } catch: { error, send in
                    await send(.saveFailed(error.localizedDescription))
                }

            case .saveSucceeded:
                return .run { _ in
                    await dismiss()
                }

            case let .saveFailed(errorMessage):
                state.validationErrors = [errorMessage]
                return .none
            }
        }
        .ifLet(\.$createIngredientForm, action: \.createIngredientForm) {
            IngredientFormReducer()
        }
    }
}
