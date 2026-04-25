import SwiftUI

// MARK: - Coachmark Manager

@Observable
final class MealPlanCoachmarkManager {
    var step: Int = 0 // 0 = inactive
    var isActive: Bool { step > 0 }
    static let totalSteps = 7
    /// The spotlight rect reported by the active spotlighted view (in global coords)
    var spotlightRect: CGRect = .zero

    func start() {
        withAnimation { step = 1 }
    }

    func next() {
        spotlightRect = .zero
        withAnimation { step += 1 }
    }

    func back() {
        guard step > 1 else { return }
        spotlightRect = .zero
        withAnimation { step -= 1 }
    }

    func finish() {
        withAnimation { step = 0 }
    }
}

// MARK: - Coachmark Tooltip

struct CoachmarkTooltip: View {
    let step: Int
    let title: String
    let description: String
    let isLast: Bool
    let onNext: () -> Void
    let onBack: (() -> Void)?
    let onSkip: () -> Void

    private let totalSteps = MealPlanCoachmarkManager.totalSteps

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Spacer()
                Button(action: onSkip) {
                    Text("Skip")
                        .font(.custom("Poppins-Medium", size: 12))
                        .foregroundStyle(Color.resvoryGray)
                }
            }

            HStack(spacing: 10) {
                Text("\(step)")
                    .font(.custom("Poppins-Bold", size: 14))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color.resvoryOrange)
                    .clipShape(Circle())

                Text(title)
                    .font(.custom("Poppins-SemiBold", size: 16))
                    .foregroundStyle(Color.resvoryDark)
            }

            Text(description)
                .font(.custom("Poppins-Regular", size: 13))
                .foregroundStyle(Color.resvoryGray)
                .lineSpacing(4)

            HStack {
                Text("Step \(step) of \(totalSteps)")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)

                Spacer()

                if let onBack, step > 1 {
                    Button(action: onBack) {
                        Text("Back")
                            .font(.custom("Poppins-SemiBold", size: 13))
                            .foregroundStyle(Color.resvoryGray)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }
                }

                Button(action: onNext) {
                    Text(isLast ? "Got it!" : "Next")
                        .font(.custom("Poppins-SemiBold", size: 13))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(isLast ? Color.resvoryGreen : Color.resvoryOrange)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 8)
    }
}

// MARK: - Spotlight Modifier (reports rect to coachmark manager)

struct CoachmarkSpotlightModifier: ViewModifier {
    let isActive: Bool
    @Environment(MealPlanCoachmarkManager.self) private var coachmark

    func body(content: Content) -> some View {
        content
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onChange(of: isActive) { _, active in
                            if active {
                                // Small delay to let layout settle after navigation
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        coachmark.spotlightRect = geo.frame(in: .global)
                                    }
                                }
                            }
                        }
                        .onAppear {
                            if isActive {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        coachmark.spotlightRect = geo.frame(in: .global)
                                    }
                                }
                            }
                        }
                }
            }
    }
}

extension View {
    func coachmarkSpotlight(_ isActive: Bool) -> some View {
        modifier(CoachmarkSpotlightModifier(isActive: isActive))
    }
}

// MARK: - Dim Overlay with Spotlight Cutout

struct CoachmarkDimOverlay: View {
    let isVisible: Bool
    @Environment(MealPlanCoachmarkManager.self) private var coachmark

    var body: some View {
        if isVisible {
            GeometryReader { geo in
                let globalOrigin = geo.frame(in: .global).origin
                let sr = coachmark.spotlightRect
                let hasSpotlight = sr.width > 0 && sr.height > 0
                let localRect = CGRect(
                    x: sr.minX - globalOrigin.x,
                    y: sr.minY - globalOrigin.y,
                    width: sr.width,
                    height: sr.height
                )

                Canvas { context, size in
                    context.fill(
                        Path(CGRect(origin: .zero, size: size)),
                        with: .color(.black.opacity(0.55))
                    )
                    if hasSpotlight {
                        let padding: CGFloat = 8
                        let spotRect = localRect.insetBy(dx: -padding, dy: -padding)
                        let spotPath = Path(roundedRect: spotRect, cornerRadius: 14)
                        context.blendMode = .destinationOut
                        context.fill(spotPath, with: .color(.white))
                    }
                }
                .compositingGroup()
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: coachmark.spotlightRect)
            }
            .ignoresSafeArea()
        }
    }
}
