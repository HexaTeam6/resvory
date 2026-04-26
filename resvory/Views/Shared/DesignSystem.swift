import SwiftUI

// MARK: - Design System
// Centralized design tokens for the Resvory app.
// Reference: Paper design "Design System" artboard.

enum DS {

    // MARK: - Colors

    enum Colors {
        // Primary
        static let primary = Color.resvoryOrange           // #FF6B35
        static let primaryBackground = Color.resvoryOrangeBackground // #FFF3ED

        // Semantic
        static let success = Color.resvoryGreen            // #34C759
        static let danger = Color.resvoryRed               // #FF3B30
        static let warning = Color.resvoryAmber            // #FF9500
        static let info = Color.resvoryBlue                // #007AFF

        // Text
        static let textPrimary = Color.resvoryDark         // #1C1C1E
        static let textSecondary = Color.resvoryGray       // #8E8E93
        static let textPlaceholder = Color(red: 199/255, green: 199/255, blue: 204/255) // #C7C7CC

        // Surfaces
        static let background = Color.resvoryBackground    // #FAFAFA
        static let card = Color.white
        static let inputBackground = Color.resvorySearchBg // #F2F2F7

        // Borders
        static let border = Color(red: 229/255, green: 229/255, blue: 234/255) // #E5E5EA
        static let borderFocused = Color.resvoryOrange     // #FF6B35
        static let borderError = Color.resvoryRed          // #FF3B30
    }

    // MARK: - Typography

    enum Typography {
        /// Page Title — 28px Bold (e.g. "New Recipe")
        static let pageTitle = Font.custom("Poppins-Bold", size: 28)

        /// Hero Title — 26px Bold (e.g. "Nasi Goreng Spesial")
        static let heroTitle = Font.custom("Poppins-Bold", size: 26)

        /// Sheet Title — 22px Bold (e.g. "New Section")
        static let sheetTitle = Font.custom("Poppins-Bold", size: 22)

        /// Section Title — 18px SemiBold (e.g. "Ingredients")
        static let sectionTitle = Font.custom("Poppins-SemiBold", size: 18)

        /// Label — 16px SemiBold (e.g. "Recipe Name *")
        static let label = Font.custom("Poppins-SemiBold", size: 16)

        /// Body Medium — 15px Medium (e.g. "Chicken Breast")
        static let bodyMedium = Font.custom("Poppins-Medium", size: 15)

        /// Body — 14px Regular (e.g. step instructions)
        static let body = Font.custom("Poppins-Regular", size: 14)

        /// Body SemiBold — 14px SemiBold (e.g. button labels)
        static let bodySemiBold = Font.custom("Poppins-SemiBold", size: 14)

        /// Small — 13px (e.g. chip labels, secondary buttons)
        static let small = Font.custom("Poppins-Regular", size: 13)
        static let smallMedium = Font.custom("Poppins-Medium", size: 13)
        static let smallSemiBold = Font.custom("Poppins-SemiBold", size: 13)

        /// Caption — 12px Regular (e.g. helper text, subtitles)
        static let caption = Font.custom("Poppins-Regular", size: 12)

        /// Caption Medium — 12px Medium (e.g. category labels)
        static let captionMedium = Font.custom("Poppins-Medium", size: 12)

        /// Tiny — 11px Regular (e.g. stat labels, image option subtitles)
        static let tiny = Font.custom("Poppins-Regular", size: 11)

        /// Input — 16px Regular (text field content)
        static let input = Font.custom("Poppins-Regular", size: 16)

        /// Stat Number — 18px Bold (e.g. "30" minutes)
        static let statNumber = Font.custom("Poppins-Bold", size: 18)

        /// Dialog Title — 18px Bold (e.g. "Delete Recipe?")
        static let dialogTitle = Font.custom("Poppins-Bold", size: 18)

        /// Dialog Button — 15px SemiBold (e.g. "Cancel", "Delete")
        static let dialogButton = Font.custom("Poppins-SemiBold", size: 15)
    }

    // MARK: - Spacing

    enum Spacing {
        /// 4px — Tight: chip padding, icon gaps
        static let xxs: CGFloat = 4

        /// 6px — Between icon and label in pills
        static let xs: CGFloat = 6

        /// 8px — Small: row gaps, inline spacing
        static let sm: CGFloat = 8

        /// 10px — Between elements in a row
        static let md: CGFloat = 10

        /// 12px — Medium: card padding, list gaps
        static let lg: CGFloat = 12

        /// 14px — Card inner padding
        static let cardPadding: CGFloat = 14

        /// 16px — Default: section gaps
        static let xl: CGFloat = 16

        /// 20px — Page horizontal padding (sheets)
        static let xxl: CGFloat = 20

        /// 24px — Page horizontal padding (main screens)
        static let pagePadding: CGFloat = 24

        /// 40px — Bottom scroll padding
        static let scrollBottom: CGFloat = 40

        /// 48px — Section vertical spacing
        static let sectionGap: CGFloat = 48
    }

    // MARK: - Radius

    enum Radius {
        /// 8px — Chips, tags, quantity badges
        static let chip: CGFloat = 8

        /// 10px — Small buttons, stepper controls
        static let smallButton: CGFloat = 10

        /// 12px — Cards, inputs, rows
        static let card: CGFloat = 12

        /// 14px — Large buttons, image cards, list rows
        static let largeButton: CGFloat = 14

        /// 16px — Share cards
        static let shareCard: CGFloat = 16

        /// 20px — Modals, pills, suggestion chips
        static let modal: CGFloat = 20

        /// Full circle
        static let circle: CGFloat = .infinity
    }

    // MARK: - Border

    enum Border {
        /// Default border width
        static let width: CGFloat = 1

        /// Input border width
        static let inputWidth: CGFloat = 1.5

        /// Dashed border dash pattern
        static let dashPattern: [CGFloat] = [5]

        /// Dashed border dash pattern (large)
        static let dashPatternLarge: [CGFloat] = [6]
    }

    // MARK: - Icon Size

    enum IconSize {
        /// 12px — Tiny icons (checkmarks in chips)
        static let tiny: CGFloat = 12

        /// 14px — Small icons (plus in pills)
        static let small: CGFloat = 14

        /// 16px — Default icons (close, trash)
        static let medium: CGFloat = 16

        /// 18px — Navigation icons (back, share)
        static let large: CGFloat = 18

        /// 22px — Dialog icons
        static let dialog: CGFloat = 22

        /// 48px — Large display icons
        static let display: CGFloat = 48
    }

    // MARK: - Component Sizes

    enum Size {
        /// 24px — Step number circle, checkbox
        static let checkbox: CGFloat = 24

        /// 28px — Create new ingredient icon
        static let smallIcon: CGFloat = 28

        /// 36px — Navigation back button
        static let navButton: CGFloat = 36

        /// 40px — Stepper buttons, image option icons
        static let stepper: CGFloat = 40

        /// 56px — Dialog icon circle
        static let dialogIcon: CGFloat = 56

        /// 300px — Dialog width
        static let dialogWidth: CGFloat = 300
    }

    // MARK: - Animation

    enum Animation {
        /// Default transition duration
        static let defaultDuration: Double = 0.25

        /// Fast transition (collapse/expand)
        static let fastDuration: Double = 0.2
    }

    // MARK: - Opacity

    enum Opacity {
        /// Overlay backdrop
        static let backdrop: Double = 0.3

        /// Disabled/used state
        static let disabled: Double = 0.6

        /// Placeholder elements
        static let placeholder: Double = 0.4

        /// Subtle background tint
        static let subtleTint: Double = 0.08

        /// Border on dashed placeholders
        static let dashedBorder: Double = 0.2
    }
}

// MARK: - Convenience View Modifiers

extension View {
    /// Apply standard card styling (white bg, rounded corners, border)
    func cardStyle() -> some View {
        self
            .background(DS.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.card)
                    .stroke(DS.Colors.inputBackground, lineWidth: DS.Border.width)
            )
    }

    /// Apply standard input field styling
    func inputStyle(hasError: Bool = false, isFocused: Bool = false) -> some View {
        self
            .padding(DS.Spacing.cardPadding)
            .background(DS.Colors.card)
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.card)
                    .stroke(
                        hasError ? DS.Colors.borderError :
                            isFocused ? DS.Colors.borderFocused :
                            DS.Colors.inputBackground,
                        lineWidth: DS.Border.inputWidth
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
    }

    /// Apply primary button styling
    func primaryButtonStyle() -> some View {
        self
            .font(DS.Typography.bodySemiBold)
            .foregroundStyle(.white)
            .padding(.horizontal, DS.Spacing.xxl)
            .padding(.vertical, DS.Spacing.sm)
            .background(DS.Colors.primary)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
    }

    /// Apply secondary pill button styling
    func secondaryPillStyle() -> some View {
        self
            .foregroundStyle(DS.Colors.primary)
            .padding(.horizontal, DS.Spacing.cardPadding)
            .padding(.vertical, DS.Spacing.xs)
            .background(DS.Colors.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.smallButton))
    }

    /// Apply section tag styling (e.g. "Bumbu Basah" chip)
    func sectionTagStyle() -> some View {
        self
            .font(DS.Typography.smallMedium)
            .foregroundStyle(DS.Colors.primary)
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.xxs)
            .background(DS.Colors.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))
    }
}
