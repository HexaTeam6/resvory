import Foundation
import SwiftData

@Model
final class RecipeStep {
    var orderIndex: Int
    var instruction: String
    var recipe: Recipe?

    init(
        orderIndex: Int,
        instruction: String,
        recipe: Recipe? = nil
    ) {
        self.orderIndex = orderIndex
        self.instruction = instruction
        self.recipe = recipe
    }
}
