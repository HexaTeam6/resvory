import SwiftUI
import SwiftData
import ComposableArchitecture

struct MealPlanListView: View {
    @Bindable var store: StoreOf<MealPlanReducer>
    @AppStorage("hasCompletedMealPlanCoachmark") private var hasCompletedCoachmark = false
    @State private var coachmark = MealPlanCoachmarkManager()

    var body: some View {
        NavigationStack {
            ZStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Meal Plan")
                        .font(.custom("Playfair Display", size: 32).weight(.bold))
                        .foregroundStyle(Color.resvoryDark)
                    Spacer()
                    Button {
                        store.send(.createMealPlanTapped)
                        if coachmark.step == 1 { coachmark.next() }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.resvoryOrange)
                            .clipShape(Circle())
                    }
                    .coachmarkSpotlight(coachmark.step == 1)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                // Duration filter chips
                HStack(spacing: 10) {
                    ForEach(MealPlanReducer.MealPlanDuration.allCases, id: \.rawValue) { dur in
                        let isSelected = store.durationFilter == dur
                        Button { store.send(.durationFilterTapped(dur)) } label: {
                            Text(dur.label)
                                .font(.custom("Poppins-Medium", size: 13))
                                .foregroundStyle(isSelected ? .white : Color.resvoryGray)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(isSelected ? Color.resvoryOrange : Color.resvorySearchBg)
                                .clipShape(Capsule())
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)

                if store.filteredMealPlans.isEmpty {
                    Spacer()
                    if store.durationFilter != nil && !store.mealPlans.isEmpty {
                        EmptyStateView(
                            icon: "calendar",
                            title: "No Matching Plans",
                            message: "No meal plans with this duration"
                        )
                    } else {
                        EmptyStateView(
                            icon: "calendar",
                            title: "No Meal Plans",
                            message: "Tap + to create your first meal plan"
                        )
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(store.filteredMealPlans.elements, id: \.persistentModelID) { plan in
                                MealPlanCardView(plan: plan, onEditTapped: {
                                    store.send(.mealPlanTapped(plan))
                                }, onDeleteTapped: {
                                    store.send(.confirmDeleteMealPlan(plan))
                                }, onViewGroceryList: {
                                    store.send(.viewGroceryList(plan))
                                    if coachmark.step == 6 { coachmark.next() }
                                }, onRecipeTapped: { recipe, dayId in
                                    store.send(.recipeTappedInPlan(recipe, dayId: dayId))
                                }, cookedKeys: store.cookedKeys, coachmarkStep: coachmark.step)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 16)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear { store.send(.onAppear) }
            .sheet(isPresented: Binding(
                get: { store.showSelectRecipe },
                set: { if !$0 { store.send(.dismissSelectRecipe) } }
            )) {
                selectRecipeSheet
            }
            // Coachmark dim overlay + tooltip for step 1 and 6
            CoachmarkDimOverlay(isVisible: coachmark.step == 1 || coachmark.step == 6)

            if coachmark.step == 1 {
                GeometryReader { geo in
                    let globalOrigin = geo.frame(in: .global).origin
                    let sr = coachmark.spotlightRect
                    let tooltipTop = sr.maxY - globalOrigin.y + 16

                    Color.clear
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .overlay(alignment: .topLeading) {
                            CoachmarkTooltip(
                                step: 1,
                                title: "Create a Meal Plan",
                                description: "Tap the + button to start planning your meals for the week.",
                                isLast: false,
                                onNext: {
                                    store.send(.createMealPlanTapped)
                                    coachmark.next()
                                },
                                onBack: nil,
                                onSkip: { completeCoachmark() }
                            )
                            .padding(.horizontal, 30)
                            .offset(y: sr.height > 0 ? tooltipTop : 120)
                        }
                }
                .ignoresSafeArea()
            }

            if coachmark.step == 6 {
                GeometryReader { geo in
                    let globalOrigin = geo.frame(in: .global).origin
                    let sr = coachmark.spotlightRect
                    let tooltipBottom = sr.minY - globalOrigin.y - 16

                    Color.clear
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .overlay(alignment: .topLeading) {
                            CoachmarkTooltip(
                                step: 6,
                                title: "View Grocery List",
                                description: "Tap here to see all the ingredients you need to buy, organized and ready to shop.",
                                isLast: false,
                                onNext: {
                                    if let plan = store.filteredMealPlans.first {
                                        store.send(.viewGroceryList(plan))
                                    }
                                    coachmark.next()
                                },
                                onBack: nil,
                                onSkip: { completeCoachmark() }
                            )
                            .padding(.horizontal, 30)
                            .offset(y: sr.height > 0 ? max(tooltipBottom - 200, 40) : 400)
                        }
                }
                .ignoresSafeArea()
            }
            } // ZStack
            .background(Color.resvoryBackground)
            .navigationBarHidden(true)
            .overlay {
                if store.showDeleteConfirmation {
                    mealPlanDeleteConfirmation
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: store.showDeleteConfirmation)
            .onAppear {
                store.send(.onAppear)
            }
            .onChange(of: store.hasRecipes) { _, hasRecipes in
                if hasRecipes && !hasCompletedCoachmark && !coachmark.isActive {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        coachmark.start()
                    }
                }
            }
            .navigationDestination(isPresented: Binding(
                get: { store.showEditor },
                set: { if !$0 { store.send(.dismissEditor) } }
            )) {
                MealPlanEditorView(store: store, coachmark: coachmark)
            }
            .navigationDestination(isPresented: Binding(
                get: { store.showGroceryList },
                set: { if !$0 { store.send(.dismissGroceryList) } }
            )) {
                MealPlanGroceryView(store: store, coachmark: coachmark, onCoachmarkDone: { completeCoachmark() })
            }
            .navigationDestination(
                item: $store.scope(state: \.recipeDetail, action: \.recipeDetail)
            ) { detailStore in
                MealPlanRecipeDetailView(store: detailStore)
            }
        }
        .environment(coachmark)
    }

    private func completeCoachmark() {
        hasCompletedCoachmark = true
        coachmark.finish()
    }

    // MARK: - Delete Confirmation Modal

    private var mealPlanDeleteConfirmation: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture { store.send(.cancelDeleteMealPlan) }

            VStack(spacing: 16) {
                Image(systemName: "trash")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.resvoryRed)
                    .frame(width: 56, height: 56)
                    .background(Color.resvoryRed.opacity(0.08))
                    .clipShape(Circle())

                VStack(spacing: 6) {
                    Text("Delete Meal Plan?")
                        .font(.custom("Poppins-Bold", size: 18))
                        .foregroundStyle(Color.resvoryDark)

                    Text("This will also delete the grocery list for this plan. Ingredients already in your fridge won't be affected.")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundStyle(Color.resvoryGray)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 10) {
                    Button { store.send(.cancelDeleteMealPlan) } label: {
                        Text("Cancel")
                            .font(.custom("Poppins-SemiBold", size: 15))
                            .foregroundStyle(Color.resvoryDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.resvorySearchBg)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button {
                        if let plan = store.mealPlanToDelete {
                            store.send(.deleteMealPlan(plan))
                        }
                    } label: {
                        Text("Delete")
                            .font(.custom("Poppins-SemiBold", size: 15))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.resvoryRed)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding(.top, 28)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
            .frame(width: 300)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    // MARK: - Select Recipe Sheet

    @ViewBuilder
    private var selectRecipeSheet: some View {
        VStack(spacing: 0) {
            // Handle bar
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.resvoryGray.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 10)

            HStack {
                Text("Select Recipe")
                    .font(.custom("Poppins-Bold", size: 22))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
                if let dayIndex = store.selectRecipeForDayIndex {
                    let dayDate = Calendar.current.date(byAdding: .day, value: dayIndex, to: Date()) ?? Date()
                    let formatter: DateFormatter = {
                        let f = DateFormatter()
                        f.dateFormat = "EEEE"
                        return f
                    }()
                    Text("for \(formatter.string(from: dayDate))")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundStyle(Color.resvoryGray)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            SearchBarView(
                text: $store.recipeSearchText.sending(\.recipeSearchChanged),
                placeholder: "Search recipes..."
            )
            .padding(.horizontal, 20)
            .padding(.top, 10)

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Array(store.filteredAvailableRecipes.enumerated()), id: \.element.persistentModelID) { index, recipe in
                        let isSelected = store.selectedRecipeIds.contains(recipe.persistentModelID)
                        let fridgeInfo = fridgeAvailability(for: recipe)
                        let currentServings = store.recipeServings[recipe.persistentModelID] ?? 1

                        VStack(spacing: 0) {
                            Button {
                                store.send(.toggleRecipeSelection(recipe))
                            } label: {
                                HStack(spacing: 12) {
                                    RecipeImageView(
                                        photoData: recipe.photoData,
                                        iconName: recipe.iconName,
                                        size: 52
                                    )

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(recipe.name)
                                            .font(.custom("Poppins-SemiBold", size: 15))
                                            .foregroundStyle(Color.resvoryDark)
                                        Text("\(recipe.ingredients.count) ingredients · \(recipe.cookTimeMinutes) min")
                                            .font(.custom("Poppins-Regular", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                        HStack(spacing: 6) {
                                            HStack(spacing: 3) {
                                                if fridgeInfo.percentage == 100 {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 9, weight: .bold))
                                                }
                                                Text("\(fridgeInfo.percentage)% in fridge")
                                                    .font(.custom("Poppins-Medium", size: 11))
                                            }
                                            .foregroundStyle(fridgeInfo.percentage >= 75 ? Color.resvoryGreen : Color.resvoryOrange)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background((fridgeInfo.percentage >= 75 ? Color.resvoryGreen : Color.resvoryOrange).opacity(0.1))
                                            .clipShape(Capsule())

                                            Text("\(fridgeInfo.inFridge)/\(fridgeInfo.total) ingredients")
                                                .font(.custom("Poppins-Regular", size: 11))
                                                .foregroundStyle(Color.resvoryGray)
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 24))
                                        .foregroundStyle(isSelected ? Color.resvoryOrange : Color.resvoryGray.opacity(0.3))
                                }
                                .padding(14)
                            }

                            // Servings stepper when selected
                            if isSelected {
                                Divider()
                                    .padding(.horizontal, 14)
                                HStack {
                                    Text("Servings")
                                        .font(.custom("Poppins-Medium", size: 13))
                                        .foregroundStyle(Color.resvoryGray)
                                    Spacer()
                                    HStack(spacing: 14) {
                                        Button {
                                            store.send(.changeServings(recipe, currentServings - recipe.servings))
                                        } label: {
                                            Image(systemName: "minus")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundStyle(currentServings <= recipe.servings ? Color.resvoryGray.opacity(0.3) : Color.resvoryOrange)
                                                .frame(width: 30, height: 30)
                                                .background(Color.resvoryOrange.opacity(0.08))
                                                .clipShape(Circle())
                                        }
                                        .disabled(currentServings <= recipe.servings)

                                        Text("\(currentServings)")
                                            .font(.custom("Poppins-Bold", size: 16))
                                            .foregroundStyle(Color.resvoryDark)
                                            .frame(minWidth: 24)

                                        Button {
                                            store.send(.changeServings(recipe, currentServings + recipe.servings))
                                        } label: {
                                            Image(systemName: "plus")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundStyle(Color.resvoryOrange)
                                                .frame(width: 30, height: 30)
                                                .background(Color.resvoryOrange.opacity(0.08))
                                                .clipShape(Circle())
                                        }
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                            }
                        }
                        .background(Color.resvoryCardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(isSelected ? Color.resvoryOrange : Color.resvorySearchBg, lineWidth: isSelected ? 2 : 1)
                        )
                        .coachmarkSpotlight(coachmark.step == 4 && index == 0)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 80)
            }

            PrimaryButton("Add Selected (\(store.selectedRecipeIds.count))") {
                store.send(.confirmRecipeSelection)
                if coachmark.step == 4 { coachmark.next() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(Color.resvoryBackground)
        .presentationDetents([.large])
        .onChange(of: store.availableRecipes.count) { _, count in
            if coachmark.step == 4, count > 0, store.selectedRecipeIds.isEmpty {
                if let firstRecipe = store.filteredAvailableRecipes.first {
                    store.send(.toggleRecipeSelection(firstRecipe))
                }
            }
        }
        .overlay {
            // Dim overlay with spotlight cutout for select recipe step
            CoachmarkDimOverlay(isVisible: coachmark.step == 4)
        }
        .overlay {
            if coachmark.step == 4 {
                GeometryReader { geo in
                    let globalOrigin = geo.frame(in: .global).origin
                    let sr = coachmark.spotlightRect
                    let tooltipTop = sr.maxY - globalOrigin.y + 16

                    CoachmarkTooltip(
                        step: 4,
                        title: "Select & Set Servings",
                        description: "Tap a recipe to select it, then adjust the servings. Tap 'Add Selected' when done.",
                        isLast: false,
                        onNext: {
                            store.send(.confirmRecipeSelection)
                            coachmark.next()
                        },
                        onBack: nil,
                        onSkip: {
                            coachmark.finish()
                        }
                    )
                    .padding(.horizontal, 20)
                    .offset(y: sr.height > 0 ? tooltipTop : 200)
                }
            }
        }
    }

    // MARK: - Fridge Availability

    private func fridgeAvailability(for recipe: Recipe) -> (percentage: Int, inFridge: Int, total: Int) {
        let total = recipe.ingredients.count
        guard total > 0 else { return (0, 0, 0) }
        var totalPercentage: Double = 0
        var inFridge = 0
        for ri in recipe.ingredients {
            guard let ing = ri.ingredient else { continue }
            let have = store.fridgeStock[ing.persistentModelID] ?? 0
            if have > 0 {
                inFridge += 1
                let ratio = min(have / max(ri.quantity, 1), 1.0)
                totalPercentage += ratio
            }
        }
        let percentage = Int(round(totalPercentage / Double(total) * 100))
        return (percentage, inFridge, total)
    }
}

// MARK: - Meal Plan Editor (pushed page)

struct MealPlanEditorView: View {
    @Bindable var store: StoreOf<MealPlanReducer>
    var coachmark: MealPlanCoachmarkManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Duration selector cards
                VStack(alignment: .leading, spacing: 10) {
                    Text("Duration")
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundStyle(Color.resvoryDark)

                    HStack(spacing: 10) {
                        ForEach(MealPlanReducer.MealPlanDuration.allCases, id: \.rawValue) { dur in
                            let isSelected = dur.rawValue == store.editingDays.count
                            Button { store.send(.selectDuration(dur)) } label: {
                                VStack(spacing: 4) {
                                    Text("\(dur.rawValue)")
                                        .font(.custom("Poppins-Bold", size: 24))
                                    Text(dur.label)
                                        .font(.custom("Poppins-Regular", size: 11))
                                }
                                .foregroundStyle(isSelected ? Color.resvoryOrange : Color.resvoryGray)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.resvoryCardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(isSelected ? Color.resvoryOrange : Color.resvorySearchBg, lineWidth: isSelected ? 2 : 1)
                                )
                            }
                        }
                    }
                    .coachmarkSpotlight(coachmark.step == 2)
                }

                ValidationErrorBanner(errors: store.validationErrors)

                // Start date picker
                VStack(alignment: .leading, spacing: 10) {
                    Text("Start Date")
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundStyle(Color.resvoryDark)

                    DatePicker(
                        "",
                        selection: Binding(
                            get: { store.editingStartDate },
                            set: { store.send(.startDateChanged($0)) }
                        ),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .tint(Color.resvoryOrange)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.resvoryCardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Text("Plan Your Meals")
                    .font(.custom("Poppins-SemiBold", size: 14))
                    .foregroundStyle(Color.resvoryDark)

                ForEach(store.editingDays) { day in
                    let dayDate = Calendar.current.date(byAdding: .day, value: day.dayIndex, to: store.editingStartDate) ?? store.editingStartDate
                    let isToday = Calendar.current.isDateInToday(dayDate)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(dayLabel(dayDate))
                                .font(.custom("Poppins-SemiBold", size: 15))
                                .foregroundStyle(isToday ? Color.resvoryOrange : Color.resvoryDark)
                            Spacer()
                            if isToday {
                                Text("Today")
                                    .font(.custom("Poppins-Regular", size: 13))
                                    .foregroundStyle(Color.resvoryGray)
                            }
                        }

                        FlowLayout(spacing: 8) {
                            ForEach(day.recipes, id: \.persistentModelID) { recipe in
                                let servings = day.recipeServings[recipe.persistentModelID] ?? 1
                                HStack(spacing: 6) {
                                    Text(servings > 1 ? "\(recipe.name) ×\(servings)" : recipe.name)
                                        .font(.custom("Poppins-Medium", size: 13))
                                    Button {
                                        store.send(.removeRecipeFromDay(dayIndex: day.dayIndex, recipe))
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 9, weight: .bold))
                                    }
                                }
                                .foregroundStyle(Color.resvoryOrange)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.resvoryOrange.opacity(0.08))
                                .clipShape(Capsule())
                            }

                            Button {
                                store.send(.addRecipeToDay(dayIndex: day.dayIndex))
                                if coachmark.step == 3 { coachmark.next() }
                            } label: {
                                Text("+ Add recipe")
                                    .font(.custom("Poppins-Regular", size: 13))
                                    .foregroundStyle(Color.resvoryGray.opacity(0.5))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.clear)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule()
                                            .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                                            .foregroundStyle(Color.resvoryGray.opacity(0.3))
                                    )
                            }
                            .coachmarkSpotlight(coachmark.step == 3 && day.dayIndex == 0)
                        }
                    }
                    .padding(16)
                    .background(Color.resvoryCardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
                }

                PrimaryButton("Save Meal Plan") {
                    store.send(.saveMealPlan)
                    if coachmark.step == 5 { coachmark.next() }
                }
                .coachmarkSpotlight(coachmark.step == 5)
                .padding(.top, 8)
            }
            .padding(20)
        }
        .background(Color.resvoryBackground)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle(store.editingMealPlan != nil ? "Edit Meal Plan" : "New Meal Plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.resvoryDark)
                        .frame(width: 36, height: 36)
                        .background(Color.resvorySearchBg)
                        .clipShape(Circle())
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.send(.saveMealPlan)
                    if coachmark.step == 5 { coachmark.next() }
                } label: {
                    Text("Save")
                        .font(.custom("Poppins-SemiBold", size: 15))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(Color.resvoryOrange)
                        .clipShape(Capsule())
                }
                .coachmarkSpotlight(coachmark.step == 5)
            }
        }

        // Coachmark overlays for steps 2, 3, 5
        // Step 4 is in the bottom sheet — no dim overlay here during step 4
        CoachmarkDimOverlay(isVisible: [2, 3, 5].contains(coachmark.step))

        if coachmark.step == 2 {
            GeometryReader { geo in
                let globalOrigin = geo.frame(in: .global).origin
                let sr = coachmark.spotlightRect
                let tooltipTop = sr.maxY - globalOrigin.y + 16

                Color.clear
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .overlay(alignment: .topLeading) {
                        CoachmarkTooltip(
                            step: 2,
                            title: "Choose Duration",
                            description: "Pick how many days you want to plan. You can choose 1 day up to 2 weeks.",
                            isLast: false,
                            onNext: { coachmark.next() },
                            onBack: nil,
                            onSkip: { coachmark.finish() }
                        )
                        .padding(.horizontal, 30)
                        .offset(y: sr.height > 0 ? tooltipTop : 160)
                    }
            }
            .ignoresSafeArea()
        }

        if coachmark.step == 3 {
            GeometryReader { geo in
                let globalOrigin = geo.frame(in: .global).origin
                let sr = coachmark.spotlightRect
                let tooltipTop = sr.maxY - globalOrigin.y + 16

                Color.clear
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .overlay(alignment: .topLeading) {
                        CoachmarkTooltip(
                            step: 3,
                            title: "Add Recipes",
                            description: "Tap '+ Add recipe' to browse and select recipes for each day of your plan.",
                            isLast: false,
                            onNext: {
                                store.send(.addRecipeToDay(dayIndex: 0))
                                coachmark.next()
                            },
                            onBack: { coachmark.back() },
                            onSkip: { coachmark.finish() }
                        )
                        .padding(.horizontal, 30)
                        .offset(y: sr.height > 0 ? tooltipTop : 340)
                    }
            }
            .ignoresSafeArea()
        }

        if coachmark.step == 5 {
            GeometryReader { geo in
                let globalOrigin = geo.frame(in: .global).origin
                let sr = coachmark.spotlightRect
                let tooltipBottom = sr.minY - globalOrigin.y - 16

                Color.clear
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .overlay(alignment: .topLeading) {
                        CoachmarkTooltip(
                            step: 5,
                            title: "Save & Get Groceries",
                            description: "Hit Save to create your plan. Then view your auto-generated grocery list with everything you need.",
                            isLast: false,
                            onNext: {
                                store.send(.saveMealPlan)
                                coachmark.next()
                            },
                            onBack: { coachmark.back() },
                            onSkip: { coachmark.finish() }
                        )
                        .padding(.horizontal, 30)
                        .offset(y: sr.height > 0 ? max(tooltipBottom - 200, 40) : 400)
                    }
            }
            .ignoresSafeArea()
        }
        } // ZStack
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}

// MARK: - MealPlan Card

struct MealPlanCardView: View {
    let plan: MealPlan
    var onEditTapped: (() -> Void)? = nil
    var onDeleteTapped: (() -> Void)? = nil
    var onViewGroceryList: (() -> Void)? = nil
    var onRecipeTapped: ((Recipe, PersistentIdentifier) -> Void)? = nil
    var cookedKeys: Set<MealPlanReducer.CookedKey> = []
    var coachmarkStep: Int = 0
    @State private var showAllDays = false

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    private let endDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f
    }()

    private var sortedDays: [MealPlanDay] {
        plan.days.sorted { $0.dayIndex < $1.dayIndex }
    }

    private var visibleDays: [MealPlanDay] {
        showAllDays ? sortedDays : Array(sortedDays.prefix(2))
    }

    private var hiddenDayCount: Int {
        max(0, sortedDays.count - 2)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header — tap to edit
            Button { onEditTapped?() } label: {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(plan.title)
                            .font(.custom("Poppins-Bold", size: 18))
                            .foregroundStyle(Color.resvoryDark)
                        Spacer()
                        Text("Active")
                            .font(.custom("Poppins-SemiBold", size: 11))
                            .foregroundStyle(Color.resvoryGreen)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color(red: 240/255, green: 255/255, blue: 244/255))
                            .clipShape(Capsule())
                        Button { onDeleteTapped?() } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.resvoryRed.opacity(0.7))
                                .frame(width: 32, height: 32)
                                .background(Color.resvoryRed.opacity(0.08))
                                .clipShape(Circle())
                        }
                    }

                    let endDate = Calendar.current.date(byAdding: .day, value: plan.durationDays, to: plan.startDate) ?? plan.startDate
                    Text("\(dateFormatter.string(from: plan.startDate)) – \(endDateFormatter.string(from: endDate))")
                        .font(.custom("Poppins-Regular", size: 13))
                        .foregroundStyle(Color.resvoryGray)
                }
            }

            // Day rows
            ForEach(visibleDays, id: \.persistentModelID) { day in
                dayRow(day)
            }

            // Show more / less
            if hiddenDayCount > 0 {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        showAllDays.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(showAllDays ? "Show less" : "Show \(hiddenDayCount) more days")
                            .font(.custom("Poppins-Medium", size: 12))
                        Image(systemName: showAllDays ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(Color.resvoryOrange)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                }
            }

            // View Grocery List button
            PrimaryButton("View Grocery List", icon: "checkmark.square") {
                onViewGroceryList?()
            }
            .coachmarkSpotlight(coachmarkStep == 6)
            .padding(.top, 4)
        }
        .padding(16)
        .background(Color.resvoryCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    // MARK: - Day Row

    @ViewBuilder
    private func dayRow(_ day: MealPlanDay) -> some View {
        let dayDate = Calendar.current.date(byAdding: .day, value: day.dayIndex, to: plan.startDate) ?? plan.startDate
        let isToday = Calendar.current.isDateInToday(dayDate)
        let dayName = isToday ? "Today" : shortDayName(dayDate)
        let dayId = day.persistentModelID

        VStack(alignment: .leading, spacing: 6) {
            Text(dayName)
                .font(.custom("Poppins-Medium", size: 13))
                .foregroundStyle(isToday ? Color.resvoryOrange : Color.resvoryGray)

            FlowLayout(spacing: 8) {
                if day.recipes.isEmpty {
                    Text("+ Add recipe")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundStyle(Color.resvoryGray.opacity(0.4))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .overlay(
                            Capsule()
                                .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                                .foregroundStyle(Color.resvoryGray.opacity(0.2))
                        )
                } else {
                    ForEach(day.recipes, id: \.persistentModelID) { recipe in
                        let key = MealPlanReducer.CookedKey(dayId: dayId, recipeId: recipe.persistentModelID)
                        let isCooked = cookedKeys.contains(key)
                        let servings = day.recipeServings[recipe.persistentModelID] ?? 1
                        Button {
                            onRecipeTapped?(recipe, dayId)
                        } label: {
                            HStack(spacing: 6) {
                                if isCooked {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 9, weight: .bold))
                                }
                                Text(servings > 1 ? "\(recipe.name) ×\(servings)" : recipe.name)
                                    .font(.custom("Poppins-Medium", size: 13))
                                if !isCooked {
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 9, weight: .semibold))
                                }
                            }
                            .foregroundStyle(isCooked ? Color.resvoryGray : recipeColor(day.dayIndex))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background((isCooked ? Color.resvoryGray : recipeColor(day.dayIndex)).opacity(0.08))
                            .clipShape(Capsule())
                            .lineLimit(1)
                        }
                    }
                }
            }
        }
    }

    private func shortDayName(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private func recipeColor(_ dayIndex: Int) -> Color {
        let colors: [Color] = [Color.resvoryOrange, Color.resvoryGreen, Color.resvoryGold, Color.resvoryBlue]
        return colors[dayIndex % colors.count]
    }
}

// MARK: - MealPlan In Fridge Item Row

struct MealPlanInFridgeItemRow: View {
    let item: MealPlanReducer.GroceryInFridgeItem

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.resvoryGreen)
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.ingredientName)
                    .font(.custom("Poppins-Medium", size: 15))
                    .foregroundStyle(Color.resvoryGreen)
                Text("Need \(formatQty(item.needed)) \(item.unit) · Have \(formatQty(item.have)) \(item.unit)")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)
            }

            Spacer()

            Text("In stock")
                .font(.custom("Poppins-Medium", size: 11))
                .foregroundStyle(Color.resvoryGreen)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.resvoryGreen.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.resvoryGreen.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.resvoryGreen.opacity(0.15), lineWidth: 1)
        )
    }
}

// MARK: - Meal Plan Grocery View (pushed from card)

struct MealPlanGroceryView: View {
    @Bindable var store: StoreOf<MealPlanReducer>
    var coachmark: MealPlanCoachmarkManager
    var onCoachmarkDone: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var isCompleted: Bool {
        store.groceryPlan?.isGroceryCompleted ?? false
    }

    var body: some View {
        ZStack {
        VStack(spacing: 0) {
            // Header with progress
            HStack {
                Text("Grocery List")
                    .font(.custom("Playfair Display", size: 28).weight(.bold))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
                if isCompleted {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                        Text("Done")
                            .font(.custom("Poppins-SemiBold", size: 13))
                    }
                    .foregroundStyle(Color.resvoryGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(red: 240/255, green: 255/255, blue: 244/255))
                    .clipShape(Capsule())
                } else {
                    Text("\(store.purchasedGroceryItems.count)/\(store.groceryItems.count)")
                        .font(.custom("Poppins-SemiBold", size: 13))
                        .foregroundStyle(Color.resvoryGreen)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(red: 240/255, green: 255/255, blue: 244/255))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            if let plan = store.groceryPlan {
                let endDate = Calendar.current.date(byAdding: .day, value: plan.durationDays, to: plan.startDate) ?? plan.startDate
                let fmt: DateFormatter = {
                    let f = DateFormatter()
                    f.dateFormat = "MMM d"
                    return f
                }()
                Text("\(plan.title) · \(fmt.string(from: plan.startDate))–\(fmt.string(from: endDate))")
                    .font(.custom("Poppins-Regular", size: 13))
                    .foregroundStyle(Color.resvoryGray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
            }

            if store.groceryItems.isEmpty && store.groceryInFridgeItems.isEmpty {
                Spacer()
                EmptyStateView(
                    icon: "cart",
                    title: "No Groceries Needed",
                    message: "All ingredients are already in your fridge"
                )
                Spacer()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        if !store.unpurchasedGroceryItems.isEmpty {
                            Text("TO BUY")
                                .font(.custom("Poppins-SemiBold", size: 12))
                                .foregroundStyle(Color.resvoryGray)
                                .tracking(1)
                                .padding(.top, 12)

                            ForEach(Array(store.unpurchasedGroceryItems.enumerated()), id: \.element.persistentModelID) { index, item in
                                GroceryItemRow(item: item, isPurchased: false, isDisabled: isCompleted) {
                                    store.send(.toggleGroceryPurchased(item))
                                }
                                .coachmarkSpotlight(coachmark.step == 7 && index == 0)
                            }
                        }

                        if !store.purchasedGroceryItems.isEmpty {
                            Text("BOUGHT")
                                .font(.custom("Poppins-SemiBold", size: 12))
                                .foregroundStyle(Color.resvoryGray)
                                .tracking(1)
                                .padding(.top, 12)

                            ForEach(store.purchasedGroceryItems, id: \.persistentModelID) { item in
                                GroceryItemRow(item: item, isPurchased: true, isDisabled: isCompleted) {
                                    store.send(.toggleGroceryPurchased(item))
                                }
                            }
                        }

                        if !store.groceryInFridgeItems.isEmpty {
                            Text("ALREADY IN FRIDGE")
                                .font(.custom("Poppins-SemiBold", size: 12))
                                .foregroundStyle(Color.resvoryGray)
                                .tracking(1)
                                .padding(.top, 12)

                            ForEach(store.groceryInFridgeItems) { item in
                                MealPlanInFridgeItemRow(item: item)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 120)
                }

                // Mark as Done footer
                VStack(spacing: 8) {
                    if !isCompleted {
                        HStack(spacing: 6) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 12))
                            Text("Marking as done will add all bought items to your fridge")
                                .font(.custom("Poppins-Regular", size: 11))
                        }
                        .foregroundStyle(Color.resvoryGray)
                    }

                    Button {
                        store.send(.markGroceryAsDone)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                            Text(isCompleted ? "Groceries Done" : "Mark Groceries as Done")
                                .font(.custom("Poppins-SemiBold", size: 16))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isCompleted ? Color.resvoryGray.opacity(0.4) : Color.resvoryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(isCompleted)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .padding(.top, 12)
                .background(
                    LinearGradient(
                        colors: [Color.resvoryBackground.opacity(0), Color.resvoryBackground],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 40)
                    .offset(y: -40),
                    alignment: .top
                )
            }
        }
        // Coachmark overlay for step 7
        CoachmarkDimOverlay(isVisible: coachmark.step == 7)

        if coachmark.step == 7 {
            GeometryReader { geo in
                let globalOrigin = geo.frame(in: .global).origin
                let sr = coachmark.spotlightRect
                let tooltipTop = sr.maxY - globalOrigin.y + 16

                Color.clear
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .overlay(alignment: .topLeading) {
                        CoachmarkTooltip(
                            step: 7,
                            title: "Check Off Items",
                            description: "Tap the checkbox to mark items as bought while you shop. Stay organized and never miss an ingredient.",
                            isLast: true,
                            onNext: { onCoachmarkDone() },
                            onBack: nil,
                            onSkip: { onCoachmarkDone() }
                        )
                        .padding(.horizontal, 30)
                        .offset(y: sr.height > 0 ? tooltipTop : 180)
                    }
            }
            .ignoresSafeArea()
        }
        } // ZStack
        .background(Color.resvoryBackground)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.resvoryDark)
                        .frame(width: 36, height: 36)
                        .background(Color.resvorySearchBg)
                        .clipShape(Circle())
                }
            }
        }
    }
}
