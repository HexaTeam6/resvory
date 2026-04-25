import Foundation
import SwiftData

@Model
final class Recipe {
    var name: String
    var recipeDescription: String
    var photoData: Data?
    var iconName: String?
    var category: String
    var difficulty: String
    var cookTimeMinutes: Int
    var servings: Int

    @Relationship(deleteRule: .cascade, inverse: \RecipeIngredient.recipe)
    var ingredients: [RecipeIngredient] = []

    @Relationship(deleteRule: .cascade, inverse: \RecipeStep.recipe)
    var steps: [RecipeStep] = []

    var mealPlanDays: [MealPlanDay] = []

    var createdAt: Date
    var updatedAt: Date

    var hasCustomImage: Bool {
        photoData != nil || iconName != nil
    }

    init(
        name: String,
        recipeDescription: String = "",
        photoData: Data? = nil,
        iconName: String? = nil,
        category: String = "",
        difficulty: String = "Easy",
        cookTimeMinutes: Int = 0,
        servings: Int = 1,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.name = name
        self.recipeDescription = recipeDescription
        self.photoData = photoData
        self.iconName = iconName
        self.category = category
        self.difficulty = difficulty
        self.cookTimeMinutes = cookTimeMinutes
        self.servings = servings
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Recipe: Equatable {
    static func == (lhs: Recipe, rhs: Recipe) -> Bool {
        lhs.persistentModelID == rhs.persistentModelID
    }
}

extension Recipe: @unchecked Sendable {}

extension Recipe: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(persistentModelID)
    }
}
