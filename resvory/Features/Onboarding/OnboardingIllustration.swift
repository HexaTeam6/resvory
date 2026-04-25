import SwiftUI

struct OnboardingIllustration: View {
    let type: IllustrationType
    let accentColor: Color

    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(accentColor.opacity(0.08))
                .frame(width: 220, height: 220)

            Circle()
                .fill(accentColor.opacity(0.05))
                .frame(width: 180, height: 180)

            // Illustration content
            illustrationContent
        }
    }

    @ViewBuilder
    private var illustrationContent: some View {
        switch type {
        case .welcome:
            welcomeIllustration
        case .recipes:
            recipesIllustration
        case .mealPlan:
            mealPlanIllustration
        case .groceries:
            groceriesIllustration
        case .fridge:
            fridgeIllustration
        case .getStarted:
            getStartedIllustration
        }
    }

    // MARK: - Welcome

    private var welcomeIllustration: some View {
        ZStack {
            // Mascot body
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.resvoryOrange.opacity(0.8))
                .frame(width: 70, height: 90)
                .offset(y: -5)

            // Eyes
            HStack(spacing: 16) {
                Circle().fill(.white).frame(width: 10, height: 10)
                Circle().fill(.white).frame(width: 10, height: 10)
            }
            .offset(y: -12)

            // Smile
            SmileShape()
                .stroke(.white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 20, height: 10)
                .offset(y: 8)

            // Shadow
            Ellipse()
                .fill(Color.resvoryOrange.opacity(0.2))
                .frame(width: 60, height: 14)
                .offset(y: 50)

            // Sparkles
            sparkle(color: .resvoryGold, size: 10, x: -70, y: -40)
            sparkle(color: .resvoryGreen, size: 8, x: 75, y: -50)
            sparkle(color: .resvoryOrange, size: 6, x: -80, y: 30)
            sparkle(color: .resvoryGold, size: 12, x: 80, y: 20)
        }
    }

    // MARK: - Recipes

    private var recipesIllustration: some View {
        ZStack {
            // Book
            RoundedRectangle(cornerRadius: 8)
                .fill(.white)
                .frame(width: 100, height: 120)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.resvoryOrange, lineWidth: 2)
                )

            // Spine
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.resvoryOrange.opacity(0.15))
                .frame(width: 14, height: 120)
                .offset(x: -43)

            // Lines
            VStack(alignment: .leading, spacing: 10) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.resvoryOrange.opacity(0.3))
                    .frame(width: 55, height: 4)
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.resvorySearchBg)
                    .frame(width: 45, height: 3)
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.resvorySearchBg)
                    .frame(width: 50, height: 3)
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.resvorySearchBg)
                    .frame(width: 38, height: 3)
            }
            .offset(x: 8, y: -18)

            // Food dots
            HStack(spacing: 10) {
                Circle().fill(Color.resvoryGold.opacity(0.5)).frame(width: 16, height: 16)
                Circle().fill(Color.resvoryGreen.opacity(0.5)).frame(width: 16, height: 16)
            }
            .offset(x: 8, y: 30)

            // Plus button
            Circle()
                .fill(Color.resvoryOrange)
                .frame(width: 26, height: 26)
                .overlay(
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                )
                .offset(x: 48, y: -52)

            sparkle(color: .resvoryGold, size: 8, x: -80, y: -30)
            sparkle(color: .resvoryOrange, size: 10, x: 75, y: -45)
            sparkle(color: .resvoryGreen, size: 6, x: 70, y: 45)
        }
    }

    // MARK: - Meal Plan

    private var mealPlanIllustration: some View {
        ZStack {
            // Calendar
            RoundedRectangle(cornerRadius: 10)
                .fill(.white)
                .frame(width: 110, height: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.resvoryGreen, lineWidth: 2)
                )

            // Header bar
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.resvoryGreen.opacity(0.12))
                .frame(width: 110, height: 24)
                .offset(y: -38)

            // Calendar pins
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.resvoryGreen.opacity(0.5))
                .frame(width: 3, height: 16)
                .offset(x: -25, y: -52)
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.resvoryGreen.opacity(0.5))
                .frame(width: 3, height: 16)
                .offset(x: 25, y: -52)

            // Recipe chips row 1
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.resvoryOrange.opacity(0.12))
                    .frame(width: 36, height: 12)
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.resvoryGreen.opacity(0.12))
                    .frame(width: 42, height: 12)
            }
            .offset(y: -10)

            // Recipe chips row 2
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.resvoryGold.opacity(0.15))
                    .frame(width: 44, height: 12)
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.resvoryOrange.opacity(0.12))
                    .frame(width: 30, height: 12)
            }
            .offset(y: 8)

            // Recipe chips row 3
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.resvoryGreen.opacity(0.12))
                .frame(width: 38, height: 12)
                .offset(x: -18, y: 26)

            sparkle(color: .resvoryGold, size: 8, x: -80, y: -20)
            sparkle(color: .resvoryOrange, size: 10, x: 78, y: -35)
            sparkle(color: .resvoryGreen, size: 6, x: 72, y: 40)
        }
    }

    // MARK: - Groceries

    private var groceriesIllustration: some View {
        ZStack {
            // Shopping bag
            RoundedRectangle(cornerRadius: 10)
                .fill(.white)
                .frame(width: 90, height: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.resvoryGold, lineWidth: 2)
                )
                .offset(y: 8)

            // Bag handle
            BagHandleShape()
                .stroke(Color.resvoryGold, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 40, height: 24)
                .offset(y: -40)

            // Checklist items
            VStack(alignment: .leading, spacing: 10) {
                checklistRow(checked: true)
                checklistRow(checked: true)
                checklistRow(checked: false)
                checklistRow(checked: false)
            }
            .offset(y: 10)

            sparkle(color: .resvoryGold, size: 10, x: -78, y: -25)
            sparkle(color: .resvoryOrange, size: 8, x: 76, y: -40)
            sparkle(color: .resvoryGreen, size: 6, x: -75, y: 45)
            sparkle(color: .resvoryGold, size: 8, x: 74, y: 40)
        }
    }

    private func checklistRow(checked: Bool) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 3)
                .stroke(checked ? Color.resvoryGreen : Color.resvoryGold, lineWidth: 1.5)
                .frame(width: 14, height: 14)
                .overlay(
                    checked ?
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(Color.resvoryGreen)
                    : nil
                )
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.resvoryGold.opacity(checked ? 0.3 : 0.15))
                .frame(width: CGFloat.random(in: 30...45), height: 4)
        }
    }

    // MARK: - Fridge

    private var fridgeIllustration: some View {
        ZStack {
            // Fridge body
            RoundedRectangle(cornerRadius: 10)
                .fill(.white)
                .frame(width: 80, height: 130)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.resvoryBlue, lineWidth: 2)
                )

            // Divider line
            Rectangle()
                .fill(Color.resvoryBlue.opacity(0.25))
                .frame(width: 80, height: 1.5)
                .offset(y: -5)

            // Handles
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.resvoryBlue.opacity(0.5))
                .frame(width: 4, height: 14)
                .offset(x: 30, y: -25)
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.resvoryBlue.opacity(0.5))
                .frame(width: 4, height: 14)
                .offset(x: 30, y: 15)

            // Items top shelf
            HStack(spacing: 8) {
                Circle().fill(Color.resvoryOrange.opacity(0.35)).frame(width: 16, height: 16)
                Circle().fill(Color.resvoryGreen.opacity(0.35)).frame(width: 12, height: 12)
            }
            .offset(y: -30)

            RoundedRectangle(cornerRadius: 4)
                .fill(Color.resvoryGold.opacity(0.25))
                .frame(width: 26, height: 8)
                .offset(x: -6, y: -14)

            // Items bottom shelf
            HStack(spacing: 6) {
                Circle().fill(Color.resvoryGold.opacity(0.35)).frame(width: 14, height: 14)
                Circle().fill(Color.resvoryOrange.opacity(0.35)).frame(width: 12, height: 12)
            }
            .offset(y: 25)

            RoundedRectangle(cornerRadius: 4)
                .fill(Color.resvoryGreen.opacity(0.3))
                .frame(width: 32, height: 8)
                .offset(x: -4, y: 12)

            // Expiry warning badge
            Circle()
                .fill(Color.resvoryOrange)
                .frame(width: 22, height: 22)
                .overlay(
                    Text("!")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                )
                .offset(x: 38, y: -58)

            sparkle(color: .resvoryBlue, size: 8, x: -78, y: -20)
            sparkle(color: .resvoryGold, size: 10, x: 76, y: -35)
            sparkle(color: .resvoryGreen, size: 6, x: -75, y: 45)
        }
    }

    // MARK: - Get Started

    private var getStartedIllustration: some View {
        ZStack {
            // Center checkmark
            Circle()
                .fill(Color.resvoryOrange.opacity(0.12))
                .frame(width: 80, height: 80)

            Circle()
                .fill(Color.resvoryOrange)
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                )

            // Orbiting feature icons
            featureOrb(icon: "menucard", color: .resvoryOrange, x: -60, y: -50)
            featureOrb(icon: "calendar", color: .resvoryGreen, x: 60, y: -50)
            featureOrb(icon: "refrigerator", color: .resvoryBlue, x: -60, y: 50)
            featureOrb(icon: "checklist", color: .resvoryGold, x: 60, y: 50)

            sparkle(color: .resvoryGold, size: 8, x: 0, y: -85)
            sparkle(color: .resvoryGreen, size: 6, x: -90, y: 0)
            sparkle(color: .resvoryOrange, size: 10, x: 90, y: 0)
            sparkle(color: .resvoryBlue, size: 8, x: 0, y: 85)
        }
    }

    // MARK: - Helpers

    private func sparkle(color: Color, size: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        Circle()
            .fill(color.opacity(0.45))
            .frame(width: size, height: size)
            .offset(x: x, y: y)
    }

    private func featureOrb(icon: String, color: Color, x: CGFloat, y: CGFloat) -> some View {
        Circle()
            .fill(.white)
            .frame(width: 32, height: 32)
            .overlay(
                Circle().stroke(color, lineWidth: 1.5)
            )
            .overlay(
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundStyle(color)
            )
            .offset(x: x, y: y)
    }
}

// MARK: - Custom Shapes

struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

struct BagHandleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let startX = rect.minX + rect.width * 0.2
        let endX = rect.maxX - rect.width * 0.2
        path.move(to: CGPoint(x: startX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: endX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        return path
    }
}
