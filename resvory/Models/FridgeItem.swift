import Foundation
import SwiftData

@Model
final class FridgeItem {
    var ingredient: Ingredient?
    var quantity: Double
    var purchaseDate: Date
    var expiryDate: Date

    var isExpired: Bool {
        Date() > expiryDate
    }

    var isExpiringSoon: Bool {
        guard !isExpired else { return false }
        let twoDaysFromNow = Calendar.current.date(
            byAdding: .day, value: 2, to: Date()
        ) ?? Date()
        return expiryDate <= twoDaysFromNow
    }

    init(
        ingredient: Ingredient? = nil,
        quantity: Double,
        purchaseDate: Date = .now,
        expiryDate: Date
    ) {
        self.ingredient = ingredient
        self.quantity = quantity
        self.purchaseDate = purchaseDate
        self.expiryDate = expiryDate
    }
}

extension FridgeItem: Equatable {
    static func == (lhs: FridgeItem, rhs: FridgeItem) -> Bool {
        lhs.persistentModelID == rhs.persistentModelID
    }
}

extension FridgeItem: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(persistentModelID)
    }
}

extension FridgeItem: @unchecked Sendable {}
