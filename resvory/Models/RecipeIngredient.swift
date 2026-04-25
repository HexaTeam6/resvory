import Foundation
import SwiftData

@Model
final class RecipeIngredient {
    var quantity: Double
    var unit: String
    var section: String?
    var ingredient: Ingredient?
    var recipe: Recipe?

    init(
        quantity: Double,
        unit: String,
        section: String? = nil,
        ingredient: Ingredient? = nil,
        recipe: Recipe? = nil
    ) {
        self.quantity = quantity
        self.unit = unit
        self.section = section
        self.ingredient = ingredient
        self.recipe = recipe
    }
}
