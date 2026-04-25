import Foundation
import SwiftData

@Model
final class GroceryItem {
    var ingredient: Ingredient?
    var totalQuantity: Double
    var neededQuantity: Double
    var unit: String
    var isPurchased: Bool
    var mealPlan: MealPlan?

    /// How much is covered by fridge stock
    var fridgeCovered: Double {
        max(0, neededQuantity - totalQuantity)
    }

    init(
        ingredient: Ingredient? = nil,
        totalQuantity: Double,
        neededQuantity: Double = 0,
        unit: String,
        isPurchased: Bool = false,
        mealPlan: MealPlan? = nil
    ) {
        self.ingredient = ingredient
        self.totalQuantity = totalQuantity
        self.neededQuantity = neededQuantity > 0 ? neededQuantity : totalQuantity
        self.unit = unit
        self.isPurchased = isPurchased
        self.mealPlan = mealPlan
    }
}

extension GroceryItem: Equatable {
    static func == (lhs: GroceryItem, rhs: GroceryItem) -> Bool {
        lhs.persistentModelID == rhs.persistentModelID
    }
}

extension GroceryItem: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(persistentModelID)
    }
}

extension GroceryItem: @unchecked Sendable {}
