import Foundation
import SwiftData

@Model
final class Ingredient {
    var name: String
    var category: String
    var defaultUnit: String
    var expiryDurationDays: Int

    @Relationship(inverse: \RecipeIngredient.ingredient)
    var recipeIngredients: [RecipeIngredient] = []

    @Relationship(inverse: \FridgeItem.ingredient)
    var fridgeItems: [FridgeItem] = []

    init(
        name: String,
        category: String = "",
        defaultUnit: String,
        expiryDurationDays: Int
    ) {
        self.name = name
        self.category = category
        self.defaultUnit = defaultUnit
        self.expiryDurationDays = expiryDurationDays
    }
}

extension Ingredient: Equatable {
    static func == (lhs: Ingredient, rhs: Ingredient) -> Bool {
        lhs.persistentModelID == rhs.persistentModelID
    }
}

extension Ingredient: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(persistentModelID)
    }
}

extension Ingredient: @unchecked Sendable {}
