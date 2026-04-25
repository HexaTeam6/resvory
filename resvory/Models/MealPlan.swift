import Foundation
import SwiftData

@Model
final class MealPlan {
    var title: String
    var durationDays: Int
    var startDate: Date
    var isGroceryCompleted: Bool

    @Relationship(deleteRule: .cascade, inverse: \MealPlanDay.mealPlan)
    var days: [MealPlanDay] = []

    var createdAt: Date

    init(
        title: String,
        durationDays: Int,
        startDate: Date = .now,
        isGroceryCompleted: Bool = false,
        createdAt: Date = .now
    ) {
        self.title = title
        self.durationDays = durationDays
        self.startDate = startDate
        self.isGroceryCompleted = isGroceryCompleted
        self.createdAt = createdAt
    }
}

extension MealPlan: Equatable {
    static func == (lhs: MealPlan, rhs: MealPlan) -> Bool {
        lhs.persistentModelID == rhs.persistentModelID
    }
}

extension MealPlan: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(persistentModelID)
    }
}

extension MealPlan: @unchecked Sendable {}
