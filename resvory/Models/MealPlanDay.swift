import Foundation
import SwiftData

@Model
final class MealPlanDay {
    var dayIndex: Int
    var mealPlan: MealPlan?
    var recipeServingsData: [String: Int] = [:]
    var cookedRecipeIds: [String] = []

    @Relationship(inverse: \Recipe.mealPlanDays)
    var recipes: [Recipe] = []

    /// Convenience accessor using PersistentIdentifier keys
    var recipeServings: [PersistentIdentifier: Int] {
        get {
            var result: [PersistentIdentifier: Int] = [:]
            for recipe in recipes {
                let key = "\(recipe.persistentModelID)"
                result[recipe.persistentModelID] = recipeServingsData[key] ?? recipe.servings
            }
            return result
        }
    }

    func setServings(_ servings: Int, for recipeId: PersistentIdentifier) {
        let key = "\(recipeId)"
        recipeServingsData[key] = servings
    }

    func markCooked(_ recipeName: String) {
        if !cookedRecipeIds.contains(recipeName) {
            cookedRecipeIds.append(recipeName)
        }
    }

    func isRecipeCooked(_ recipeName: String) -> Bool {
        return cookedRecipeIds.contains(recipeName)
    }

    init(
        dayIndex: Int,
        mealPlan: MealPlan? = nil
    ) {
        self.dayIndex = dayIndex
        self.mealPlan = mealPlan
    }
}

extension MealPlanDay: Equatable {
    static func == (lhs: MealPlanDay, rhs: MealPlanDay) -> Bool {
        lhs.persistentModelID == rhs.persistentModelID
    }
}

extension MealPlanDay: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(persistentModelID)
    }
}

extension MealPlanDay: @unchecked Sendable {}
