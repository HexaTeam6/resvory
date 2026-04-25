import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Welcome to Resvory",
            description: "Your personal kitchen companion. Manage recipes, plan meals, and never waste food again.",
            illustration: .welcome,
            color: Color.resvoryOrange
        ),
        OnboardingPage(
            title: "Your Recipe Collection",
            description: "Save and organize all your favorite recipes. Add ingredients, steps, and photos to each one.",
            illustration: .recipes,
            color: Color.resvoryOrange
        ),
        OnboardingPage(
            title: "Plan Your Meals",
            description: "Create meal plans for 1 day to 2 weeks. Set servings and auto-generate your grocery list.",
            illustration: .mealPlan,
            color: Color.resvoryGreen
        ),
        OnboardingPage(
            title: "Smart Grocery List",
            description: "Auto-generate grocery lists from your meal plan. Check off items as you shop.",
            illustration: .groceries,
            color: Color.resvoryAmber
        ),
        OnboardingPage(
            title: "Track Your Fridge",
            description: "Know what's in your fridge, track expiry dates, and reduce food waste with smart alerts.",
            illustration: .fridge,
            color: Color.resvoryBlue
        ),
        OnboardingPage(
            title: "You're All Set!",
            description: "Start cooking smarter. Add your first recipe and let Resvory handle the rest.",
            illustration: .getStarted,
            color: Color.resvoryOrange
        ),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Skip button
            if currentPage < pages.count - 1 {
                HStack {
                    Spacer()
                    Button { hasCompletedOnboarding = true } label: {
                        Text("Skip")
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundStyle(Color.resvoryGray)
                    }
                    .padding(.trailing, 24)
                    .padding(.top, 16)
                }
            } else {
                Spacer().frame(height: 46)
            }

            // Page content
            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    VStack(spacing: 0) {
                        Spacer()
                        OnboardingIllustration(type: page.illustration, accentColor: page.color)
                            .frame(width: 260, height: 260)
                        Spacer().frame(height: 48)
                        Text(page.title)
                            .font(.custom("Poppins-Bold", size: 28).weight(.black))
                            .foregroundStyle(Color.resvoryDark)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        Spacer().frame(height: 12)
                        Text(page.description)
                            .font(.custom("Poppins-Regular", size: 15))
                            .foregroundStyle(Color.resvoryGray)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 40)
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: currentPage)

            // Dots
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(i == currentPage ? Color.resvoryOrange : Color.resvorySearchBg)
                        .frame(width: i == currentPage ? 24 : 8, height: 8)
                        .animation(.easeInOut(duration: 0.2), value: currentPage)
                }
            }
            .padding(.bottom, 32)

            // Button
            Button {
                if currentPage < pages.count - 1 {
                    withAnimation { currentPage += 1 }
                } else {
                    hasCompletedOnboarding = true
                }
            } label: {
                Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                    .font(.custom("Poppins-SemiBold", size: 16))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.resvoryOrange)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 48)
        }
        .background(Color.resvoryBackground)
    }
}

#Preview {
    OnboardingView()
}

// MARK: - Data Model

struct OnboardingPage {
    let title: String
    let description: String
    let illustration: IllustrationType
    let color: Color
}

enum IllustrationType {
    case welcome, recipes, mealPlan, groceries, fridge, getStarted
}
