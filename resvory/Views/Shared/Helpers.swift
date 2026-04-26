import SwiftUI

// MARK: - Quantity Formatting

/// Formats a quantity: shows decimals only when needed (e.g. 2 → "2", 2.5 → "2.5", 2.75 → "2.75")
func formatQty(_ value: Double) -> String {
    if value.truncatingRemainder(dividingBy: 1) == 0 {
        return String(format: "%.0f", value)
    } else if (value * 10).truncatingRemainder(dividingBy: 1) == 0 {
        return String(format: "%.1f", value)
    } else {
        return String(format: "%.2f", value)
    }
}

// MARK: - Ingredient Category Ordering

let ingredientCategoryOrder: [String] = [
    "Protein", "Vegetables", "Fruits", "Spices", "Sauce", "Dairy", "Oil & Fat", "Grains"
]

func ingredientCategorySortIndex(_ category: String) -> Int {
    ingredientCategoryOrder.firstIndex(of: category) ?? ingredientCategoryOrder.count
}

// MARK: - Ingredient Section Ordering

func orderedSections(from ingredients: [RecipeIngredient]) -> [String] {
    var seen = Set<String>()
    var result: [String] = []
    for ri in ingredients {
        let sec = (ri.section ?? "").isEmpty ? "Other" : ri.section!
        if !seen.contains(sec) {
            seen.insert(sec)
            result.append(sec)
        }
    }
    return result
}

// MARK: - View Modifiers

struct PlainInputStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .foregroundStyle(Color.resvoryDark)
            .tint(Color.resvoryOrange)
    }
}

extension View {
    func plainInputStyle() -> some View {
        modifier(PlainInputStyle())
    }

    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
