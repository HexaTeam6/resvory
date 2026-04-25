import SwiftUI
import CoreText

// MARK: - App Font Utility

enum AppFont {
    // Poppins weights
    static func poppins(_ weight: PoppinsWeight = .regular, size: CGFloat) -> Font {
        .custom(weight.fontName, size: size)
    }

    enum PoppinsWeight: String, CaseIterable {
        case thin = "Poppins-Thin"
        case thinItalic = "Poppins-ThinItalic"
        case extraLight = "Poppins-ExtraLight"
        case extraLightItalic = "Poppins-ExtraLightItalic"
        case light = "Poppins-Light"
        case lightItalic = "Poppins-LightItalic"
        case regular = "Poppins-Regular"
        case italic = "Poppins-Italic"
        case medium = "Poppins-Medium"
        case mediumItalic = "Poppins-MediumItalic"
        case semiBold = "Poppins-SemiBold"
        case semiBoldItalic = "Poppins-SemiBoldItalic"
        case bold = "Poppins-Bold"
        case boldItalic = "Poppins-BoldItalic"
        case extraBold = "Poppins-ExtraBold"
        case extraBoldItalic = "Poppins-ExtraBoldItalic"
        case black = "Poppins-Black"
        case blackItalic = "Poppins-BlackItalic"

        var fontName: String { rawValue }
    }

    /// Register all Poppins fonts from the bundle at runtime.
    /// Call once at app launch before any UI renders.
    static func registerFonts() {
        for weight in PoppinsWeight.allCases {
            registerFont(named: weight.rawValue, ext: "ttf", subdirectory: "Poppins")
        }
    }

    private static func registerFont(named name: String, ext: String, subdirectory: String?) {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext, subdirectory: subdirectory)
                ?? Bundle.main.url(forResource: name, withExtension: ext) else {
            print("⚠️ Font file not found: \(subdirectory ?? "")/\(name).\(ext)")
            return
        }
        var error: Unmanaged<CFError>?
        if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
            let desc = error?.takeRetainedValue().localizedDescription ?? "unknown"
            // "already registered" is fine — ignore it
            if !desc.contains("already registered") {
                print("⚠️ Failed to register font \(name): \(desc)")
            }
        }
    }

    /// Debug helper — prints all registered font names containing "Poppins".
    static func printRegisteredFonts() {
        for family in UIFont.familyNames.sorted() {
            let names = UIFont.fontNames(forFamilyName: family)
            guard names.contains(where: { $0.contains("Poppins") }) else { continue }
            print("Family: \(family)")
            for name in names { print("  → \(name)") }
        }
    }
}
