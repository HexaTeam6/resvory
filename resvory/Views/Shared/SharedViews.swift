import SwiftUI

// MARK: - Color Theme

extension Color {
    static let resvoryOrange = Color(red: 1.0, green: 107/255, blue: 53/255) // #FF6B35
    static let resvoryOrangeBackground = Color(red: 255/255, green: 243/255, blue: 237/255)
    static let resvoryBackground = Color(red: 250/255, green: 250/255, blue: 250/255) // #FAFAFA
    static let resvoryCardBackground = Color.white
    static let resvoryGreen = Color(red: 52/255, green: 199/255, blue: 89/255) // #34C759
    static let resvoryAmber = Color(red: 255/255, green: 149/255, blue: 0/255) // #FF9500
    static let resvoryRed = Color(red: 255/255, green: 59/255, blue: 48/255) // #FF3B30
    static let resvoryBlue = Color(red: 0/255, green: 122/255, blue: 255/255) // #007AFF
    static let resvoryGold = Color(red: 244/255, green: 162/255, blue: 97/255) // #F4A261
    static let resvoryGray = Color(red: 142/255, green: 142/255, blue: 147/255) // #8E8E93
    static let resvoryDark = Color(red: 28/255, green: 28/255, blue: 30/255) // #1C1C1E
    static let resvorySearchBg = Color(red: 242/255, green: 242/255, blue: 247/255) // #F2F2F7
}

// MARK: - Recipe Image View

struct RecipeImageView: View {
    let photoData: Data?
    let iconName: String?
    let size: CGFloat

    init(photoData: Data? = nil, iconName: String? = nil, size: CGFloat = 60) {
        self.photoData = photoData
        self.iconName = iconName
        self.size = size
    }

    var body: some View {
        Group {
            if let photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else if let iconName, !iconName.isEmpty {
                Image(systemName: iconName)
                    .font(.system(size: size * 0.4))
                    .foregroundStyle(Color.resvoryOrange)
            } else {
                Image(systemName: "fork.knife")
                    .font(.system(size: size * 0.4))
                    .foregroundStyle(.gray.opacity(0.5))
            }
        }
        .frame(width: size, height: size)
        .background(Color.resvoryOrange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Search Bar

struct SearchBarView: View {
    @Binding var text: String
    var placeholder: String = "Search..."

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.resvoryGray)
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .foregroundStyle(Color.resvoryDark)
                .font(AppFont.poppins(.regular, size: 15))
        }
        .padding(12)
        .padding(.horizontal, 4)
        .background(Color.resvorySearchBg)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Section Header

struct SectionHeaderView: View {
    let title: String
    var action: (() -> Void)?
    var actionLabel: String?

    var body: some View {
        HStack {
            Text(title)
                .font(.custom("Poppins-SemiBold", size: 16))
                .foregroundStyle(Color.resvoryDark)
            Spacer()
            if let action, let actionLabel {
                Button(action: action) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text(actionLabel)
                    }
                    .font(.custom("Poppins-Medium", size: 14))
                    .foregroundStyle(Color.resvoryOrange)
                }
            }
        }
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(Color.resvoryGray.opacity(0.4))
            Text(title)
                .font(.custom("Poppins-SemiBold", size: 18))
                .foregroundStyle(.secondary)
            Text(message)
                .font(.custom("Poppins-Regular", size: 14))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

// MARK: - Validation Error Banner

struct ValidationErrorBanner: View {
    let errors: [String]

    var body: some View {
        if !errors.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(errors, id: \.self) { error in
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.system(size: 14))
                        Text(error)
                            .font(.custom("Poppins-Regular", size: 13))
                            .foregroundStyle(.red)
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.red.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

// MARK: - Category Tag

struct CategoryTag: View {
    let text: String
    let color: Color
    let backgroundColor: Color

    var body: some View {
        Text(text)
            .font(.custom("Poppins-Medium", size: 11))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Primary Button

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
            }
            .font(.custom("Poppins-SemiBold", size: 16))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.resvoryOrange)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

// MARK: - Gradient Button

struct GradientButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
            }
            .font(.custom("Poppins-SemiBold", size: 16))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color.resvoryGreen.opacity(0.9), Color.resvoryGreen],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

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

/// Defines the display order for ingredient categories.
let ingredientCategoryOrder: [String] = [
    "Protein", "Vegetables", "Fruits", "Spices", "Sauce", "Dairy", "Oil & Fat", "Grains"
]

/// Returns a sort index for an ingredient category (lower = first).
func ingredientCategorySortIndex(_ category: String) -> Int {
    ingredientCategoryOrder.firstIndex(of: category) ?? ingredientCategoryOrder.count
}

// MARK: - Ingredient Section Ordering

/// Returns an ordered list of unique section names from recipe ingredients, preserving insertion order.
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

// MARK: - TextField Style Fix (iOS 26+)

/// Applies a plain, non-glass text field style with explicit dark text color
/// so inputs remain readable on all iOS versions.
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

    /// Dismiss keyboard when tapping outside text fields.
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}


// MARK: - Numeric Text Field (no default 0)

/// A TextField for Double input that shows a placeholder instead of 0.
struct NumericField: View {
    let placeholder: String
    @Binding var value: Double

    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.decimalPad)
            .focused($isFocused)
            .onChange(of: text) { _, newText in
                let trimmed = newText.replacingOccurrences(of: ",", with: ".")
                if let parsed = Double(trimmed), parsed > 0 {
                    value = parsed
                } else if trimmed.isEmpty {
                    value = 0
                }
            }
            .onChange(of: isFocused) { _, focused in
                if !focused {
                    // Format on blur
                    text = value > 0 ? formatQty(value) : ""
                }
            }
            .onChange(of: value) { _, newValue in
                if !isFocused {
                    text = newValue > 0 ? formatQty(newValue) : ""
                }
            }
            .onAppear {
                text = value > 0 ? formatQty(value) : ""
            }
    }
}

/// A TextField for Int input that shows a placeholder instead of 0.
struct IntField: View {
    let placeholder: String
    @Binding var value: Int

    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.numberPad)
            .focused($isFocused)
            .onChange(of: text) { _, newText in
                let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
                if let parsed = Int(trimmed), parsed > 0 {
                    value = parsed
                } else if trimmed.isEmpty {
                    value = 0
                }
            }
            .onChange(of: isFocused) { _, focused in
                if !focused {
                    // Format on blur
                    text = value > 0 ? "\(value)" : ""
                }
            }
            .onChange(of: value) { _, newValue in
                if !isFocused {
                    text = newValue > 0 ? "\(newValue)" : ""
                }
            }
            .onAppear {
                text = value > 0 ? "\(value)" : ""
            }
    }
}
