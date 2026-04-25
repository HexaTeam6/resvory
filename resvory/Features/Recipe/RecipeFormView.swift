import SwiftUI
import PhotosUI
import ComposableArchitecture

struct RecipeFormView: View {
    @Bindable var store: StoreOf<RecipeFormReducer>
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showIconPicker = false
    @State private var draggingStepId: UUID?

    var body: some View {
        VStack(spacing: 0) {
            // Custom header
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.resvoryDark)
                        .frame(width: 36, height: 36)
                        .background(Color.resvorySearchBg)
                        .clipShape(Circle())
                }

                Text(store.isEditing ? "Edit Recipe" : "New Recipe")
                    .font(AppFont.poppins(.bold, size: 28))
                    .foregroundStyle(Color.resvoryDark)
                    .padding(.leading, 12)

                Spacer()

                Button { store.send(.saveTapped) } label: {
                    Text("Save")
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(Color.resvoryOrange)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 16)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {

                    imageSourceSection
                        .padding(.bottom, 6)

                    // Recipe Name
                    formField("Recipe Name", required: true, errorKey: "name") {
                        TextField("e.g. Nasi Goreng Spesial", text: $store.name.sending(\.setName))
                            .textFieldStyle(.plain)
                            .foregroundStyle(Color.resvoryDark)
                            .font(.custom("Poppins-Regular", size: 16))
                            .padding(14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(store.fieldErrors["name"] != nil ? Color.resvoryRed : Color.resvorySearchBg, lineWidth: 1.5)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Description
                    formField("Description") {
                        TextField("Describe your recipe...", text: $store.description.sending(\.setDescription), axis: .vertical)
                            .textFieldStyle(.plain)
                            .foregroundStyle(Color.resvoryDark)
                            .font(.custom("Poppins-Regular", size: 16))
                            .lineLimit(3...6)
                            .padding(14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.resvorySearchBg, lineWidth: 1.5)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Cook Time
                    formField("Cook Time (minutes)", required: true, errorKey: "cookTime") {
                        HStack(spacing: 12) {
                            IntField(placeholder: "0", value: $store.cookTimeMinutes.sending(\.setCookTime))
                                .textFieldStyle(.plain)
                                .foregroundStyle(Color.resvoryDark)
                                .font(.custom("Poppins-Regular", size: 16))
                                .padding(14)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(store.fieldErrors["cookTime"] != nil ? Color.resvoryRed : Color.resvorySearchBg, lineWidth: 1.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            Text("min")
                                .font(.custom("Poppins-Medium", size: 15))
                                .foregroundStyle(Color.resvoryDark)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.resvorySearchBg)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Servings
                    formField("Servings", required: true, errorKey: "servings") {
                        HStack(spacing: 12) {
                            Button { store.send(.setServings(store.servings - 1)) } label: {
                                Image(systemName: "minus")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Color.resvoryDark)
                                    .frame(width: 40, height: 40)
                                    .background(Color.resvorySearchBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            Text("\(store.servings)")
                                .font(.custom("Poppins-SemiBold", size: 18))
                                .foregroundStyle(Color.resvoryDark)
                                .frame(minWidth: 50)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 16)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.resvorySearchBg, lineWidth: 1.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            Button { store.send(.setServings(store.servings + 1)) } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 40, height: 40)
                                    .background(Color.resvoryOrange)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            Text("servings")
                                .font(.custom("Poppins-Regular", size: 13))
                                .foregroundStyle(Color.resvoryGray)
                        }
                    }

                    ingredientsSection
                    stepsSection
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .dismissKeyboardOnTap()
        .background(Color.resvoryBackground)
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $showIconPicker) {
            IconPickerView { iconName in
                store.send(.iconSelected(iconName))
                showIconPicker = false
            }
        }
        .sheet(isPresented: Binding(
            get: { store.showIngredientPicker },
            set: { if !$0 { store.send(.dismissIngredientPicker) } }
        )) {
            ingredientPickerSheet
        }
        .overlay {
            if store.showDeleteSectionConfirmation {
                deleteSectionConfirmationModal
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: store.showDeleteSectionConfirmation)
    }

    // MARK: - Form Field

    private func formField<Content: View>(
        _ label: String,
        required: Bool = false,
        errorKey: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let hasError = errorKey.flatMap { store.fieldErrors[$0] } != nil

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text(label)
                    .font(.custom("Poppins-SemiBold", size: 16))
                    .foregroundStyle(hasError ? Color.resvoryRed : Color.resvoryDark)
                if required {
                    Text("*")
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundStyle(hasError ? Color.resvoryRed : Color.resvoryOrange)
                }
            }
            content()
            if let key = errorKey, let error = store.fieldErrors[key] {
                inlineError(error)
            }
        }
    }

    private func inlineError(_ message: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 12))
                .foregroundStyle(Color.resvoryRed)
            Text(message)
                .font(.custom("Poppins-Regular", size: 12))
                .foregroundStyle(Color.resvoryRed)
        }
    }

    // MARK: - Image Source Section

    @ViewBuilder
    private var imageSourceSection: some View {
        switch store.imageSource {
        case .none:
            VStack(spacing: 16) {
                HStack(spacing: 12) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        VStack(spacing: 8) {
                            ZStack {
                                Rectangle()
                                    .fill(Color.resvoryOrangeBackground)
                                    .frame(width: 40, height: 40)
                                    .cornerRadius(10)

                                Image(systemName: "photo.on.rectangle")
                                    .font(.system(size: 18))
                                    .foregroundStyle(Color.resvoryOrange)
                            }

                            Text("Upload Photo")
                                .font(.custom("Poppins-SemiBold", size: 14))
                                .foregroundStyle(Color.resvoryDark)

                            Text("From gallery")
                                .font(.custom("Poppins-Regular", size: 11))
                                .foregroundStyle(Color.resvoryGray)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 120)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                                .foregroundStyle(Color.resvoryGray.opacity(0.3))
                        )
                    }
                    .onChange(of: selectedPhoto) { _, newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                store.send(.photoSelected(data))
                            }
                        }
                    }

                    Button { showIconPicker = true } label: {
                        VStack(spacing: 8) {
                            ZStack {
                                Rectangle()
                                    .fill(Color.resvoryOrangeBackground)
                                    .frame(width: 40, height: 40)
                                    .cornerRadius(10)

                                Image(systemName: "square.grid.2x2")
                                    .font(.system(size: 18))
                                    .foregroundStyle(Color.resvoryOrange)
                            }

                            Text("Choose Icon")
                                .font(.custom("Poppins-SemiBold", size: 14))
                                .foregroundStyle(Color.resvoryDark)

                            Text("Pick a food icon")
                                .font(.custom("Poppins-Regular", size: 11))
                                .foregroundStyle(Color.resvoryGray)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 120)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                                .foregroundStyle(Color.resvoryGray.opacity(0.3))
                        )
                    }
                }

                Text("Optional — a default icon will be used if skipped")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)
                    .frame(maxWidth: .infinity, alignment: .center)
            }

        case let .photo(data):
            if let uiImage = UIImage(data: data) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                    Button { store.send(.removeImage); selectedPhoto = nil } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                    }
                    .padding(8)
                }
            }

        case let .icon(iconName):
            ZStack(alignment: .topTrailing) {
                HStack {
                    Spacer()
                    Image(systemName: iconName)
                        .font(.system(size: 48))
                        .foregroundStyle(Color.resvoryOrange)
                    Spacer()
                }
                .frame(height: 120)
                .background(Color.resvoryOrange.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 14))

                Button { store.send(.removeImage) } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.gray)
                }
                .padding(8)
            }
        }
    }

    // MARK: - Ingredients Section

    @ViewBuilder
    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                HStack(spacing: 4) {
                    Text("Ingredients")
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundStyle(store.fieldErrors["ingredients"] != nil ? Color.resvoryRed : Color.resvoryDark)
                    Text("*")
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundStyle(store.fieldErrors["ingredients"] != nil ? Color.resvoryRed : Color.resvoryOrange)
                }
                Spacer()

                if !store.ingredientSections.isEmpty {
                    Button { store.send(.addSectionTapped) } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.system(size: 10, weight: .bold))
                            Text("Add Section")
                                .font(.custom("Poppins-SemiBold", size: 13))
                        }
                        .foregroundStyle(Color.resvoryOrange)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.resvoryOrangeBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }

            // Description text
            Text("Group ingredients into sections (e.g. Bumbu Basah, Bumbu Kering)")
                .font(.custom("Poppins-Regular", size: 12))
                .foregroundStyle(Color.resvoryGray)

            if store.ingredientSections.isEmpty {
                // No sections yet — show flat list (backward compatible)
                ForEach(store.ingredients) { row in
                    ingredientRowView(row: row)
                }

                ingredientPickerPlaceholder {
                    store.send(.openIngredientPicker)
                }

                addNewSectionButton
            } else {
                // Sectioned view
                ForEach(store.ingredientSections, id: \.self) { section in
                    sectionView(section: section)
                }

                addNewSectionButton
            }

            if let error = store.fieldErrors["ingredients"] {
                inlineError(error)
            }
        }
        .sheet(isPresented: Binding(
            get: { store.showAddSectionSheet },
            set: { if !$0 { store.send(.dismissAddSection) } }
        )) {
            addSectionSheet
        }
    }

    // MARK: - Section View

    @ViewBuilder
    private func sectionView(section: String) -> some View {
        let sectionIngredients = store.ingredients.filter { $0.section == section }
        let isCollapsed = store.collapsedSections.contains(section)

        VStack(alignment: .leading, spacing: 8) {
            // Section header
            HStack(spacing: 8) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        _ = store.send(.toggleSectionCollapse(section))
                    }
                } label: {
                    Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.resvoryGray)
                }

                Text(section)
                    .font(.custom("Poppins-Medium", size: 13))
                    .foregroundStyle(Color.resvoryOrange)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.resvoryOrangeBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                Text("\(sectionIngredients.count) items")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.resvoryGray)

                Spacer()

                Button { store.send(.deleteSectionTapped(section)) } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.resvoryGray)
                }
            }

            if !isCollapsed {
                // Ingredient rows in this section
                ForEach(sectionIngredients) { row in
                    ingredientRowView(row: row)
                }

                // Placeholder row for this section
                ingredientPickerPlaceholder {
                    store.send(.openIngredientPickerForSection(section))
                }
            }
        }
    }

    // MARK: - Delete Section Confirmation Modal

    private var deleteSectionConfirmationModal: some View {
        let sectionName = store.sectionToDelete ?? ""
        let count = store.ingredients.filter { $0.section == sectionName }.count

        return ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture { store.send(.cancelDeleteSection) }

            VStack(spacing: 16) {
                // Trash icon
                Image(systemName: "trash")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.resvoryRed)
                    .frame(width: 56, height: 56)
                    .background(Color.resvoryRed.opacity(0.08))
                    .clipShape(Circle())

                // Text
                VStack(spacing: 6) {
                    Text("Delete Section?")
                        .font(.custom("Poppins-Bold", size: 18))
                        .foregroundStyle(Color.resvoryDark)

                    Text("Are you sure you want to delete \"\(sectionName)\"? All \(count) ingredients in this section will be removed.")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundStyle(Color.resvoryGray)
                        .multilineTextAlignment(.center)
                }

                // Buttons
                HStack(spacing: 10) {
                    Button { store.send(.cancelDeleteSection) } label: {
                        Text("Cancel")
                            .font(.custom("Poppins-SemiBold", size: 15))
                            .foregroundStyle(Color.resvoryDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.resvorySearchBg)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button { store.send(.confirmDeleteSection) } label: {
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

    // MARK: - Ingredient Row

    private func ingredientRowView(row: RecipeIngredientRow) -> some View {
        HStack(spacing: 10) {
            Text(row.name.isEmpty ? "Ingredient" : row.name)
                .font(.custom("Poppins-Regular", size: 14))
                .foregroundStyle(row.name.isEmpty ? Color.resvoryGray : Color.resvoryDark)
                .frame(maxWidth: .infinity, alignment: .leading)

            NumericField(placeholder: "0", value: Binding(
                get: { row.quantity },
                set: { store.send(.updateIngredientRow(id: row.id, .setQuantity($0))) }
            ))
            .textFieldStyle(.plain)
            .font(.custom("Poppins-Bold", size: 14))
            .foregroundStyle(Color.resvoryOrange)
            .frame(width: 60)
            .multilineTextAlignment(.center)
            .padding(8)
            .background(Color.resvoryOrangeBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(row.unit.isEmpty ? "g" : row.unit)
                .font(.custom("Poppins-Regular", size: 14))
                .foregroundStyle(Color.resvoryDark)
                .frame(width: 50)
                .multilineTextAlignment(.center)
                .padding(8)
                .background(Color.resvorySearchBg)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Button { store.send(.removeIngredientRow(id: row.id)) } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.resvoryGray)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.resvorySearchBg, lineWidth: 1)
        )
    }

    // MARK: - Ingredient Picker Placeholder

    private func ingredientPickerPlaceholder(action: @escaping () -> Void) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "plus.circle.fill")
                .foregroundStyle(Color.resvoryOrange.opacity(0.4))
            Text("Select ingredient...")
                .font(.custom("Poppins-Italic", size: 14))
                .foregroundStyle(Color.resvoryOrange.opacity(0.4))
            Spacer()
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                .foregroundStyle(Color.resvoryOrange.opacity(0.2))
        )
        .onTapGesture { action() }
    }

    // MARK: - Add New Section Button

    private var addNewSectionButton: some View {
        Button { store.send(.addSectionTapped) } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.rectangle")
                    .font(.system(size: 14, weight: .semibold))
                Text("Add New Section")
                    .font(.custom("Poppins-SemiBold", size: 14))
            }
            .foregroundStyle(Color.resvoryOrange)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.resvoryOrangeBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                    .foregroundStyle(Color.resvoryOrange.opacity(0.3))
            )
        }
    }

    // MARK: - Add Section Sheet

    private var addSectionSheet: some View {
        VStack(spacing: 0) {
            // Handle
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(red: 209/255, green: 209/255, blue: 214/255))
                .frame(width: 40, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 16)

            // Header
            HStack {
                Text("New Section")
                    .font(AppFont.poppins(.bold, size: 22))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
                Button {
                    store.send(.confirmAddSection)
                } label: {
                    Text("Done")
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(store.newSectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.resvoryGray : Color.resvoryOrange)
                        .cornerRadius(12)
                }
                .disabled(store.newSectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)

            VStack(alignment: .leading, spacing: 24) {
                // Section name input
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 4) {
                        Text("Section Name")
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundStyle(Color.resvoryDark)
                        Text("*")
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundStyle(Color.resvoryOrange)
                    }

                    TextField("e.g. Bumbu Halus", text: Binding(
                        get: { store.newSectionName },
                        set: { store.send(.setNewSectionName($0)) }
                    ))
                    .textFieldStyle(.plain)
                    .foregroundStyle(Color.resvoryDark)
                    .font(.custom("Poppins-Regular", size: 15))
                    .padding(14)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.resvoryOrange, lineWidth: 1.5)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Text("Give your section a descriptive name")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundStyle(Color.resvoryGray)
                }

                // Suggestions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Suggestions")
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundStyle(Color.resvoryDark)

                    FlowLayout(spacing: 8) {
                        ForEach(RecipeFormReducer.State.sectionSuggestions, id: \.self) { suggestion in
                            let isUsed = store.ingredientSections.contains(suggestion)
                            Button {
                                if !isUsed {
                                    store.send(.setNewSectionName(suggestion))
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    if isUsed {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 10, weight: .bold))
                                    }
                                    Text(suggestion)
                                        .font(.custom("Poppins-Medium", size: 13))
                                }
                                .foregroundStyle(isUsed ? Color.resvoryOrange : Color.resvoryGray)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(isUsed ? Color.resvoryOrangeBackground : Color.resvorySearchBg)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(isUsed ? Color.resvoryOrange.opacity(0.3) : Color.resvorySearchBg, lineWidth: 1)
                                )
                                .opacity(isUsed ? 0.6 : 1)
                            }
                            .disabled(isUsed)
                        }
                    }
                }

                // Existing sections
                if !store.ingredientSections.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Existing Sections")
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundStyle(Color.resvoryDark)

                        ForEach(store.ingredientSections, id: \.self) { section in
                            let count = store.ingredients.filter { $0.section == section }.count
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.resvoryOrange)
                                    .frame(width: 4, height: 20)

                                Text(section)
                                    .font(.custom("Poppins-Medium", size: 14))
                                    .foregroundStyle(Color.resvoryDark)

                                Spacer()

                                Text("\(count) ingredients")
                                    .font(.custom("Poppins-Regular", size: 12))
                                    .foregroundStyle(Color.resvoryGray)
                            }
                            .padding(14)
                            .background(Color.resvorySearchBg.opacity(0.5))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .background(Color.resvoryBackground)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Steps Section

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 4) {
                    Text("Cooking Steps")
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundStyle(store.fieldErrors["steps"] != nil ? Color.resvoryRed : Color.resvoryDark)
                    Text("*")
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundStyle(store.fieldErrors["steps"] != nil ? Color.resvoryRed : Color.resvoryOrange)
                }
                Spacer()
            }

            ForEach(Array(store.steps.enumerated()), id: \.element.id) { index, step in
                HStack(alignment: .center, spacing: 10) {
                    // 6-dot drag grip (visual indicator)
                    VStack(spacing: 3) {
                        ForEach(0..<3, id: \.self) { _ in
                            HStack(spacing: 4) {
                                Circle().fill(Color(red: 199/255, green: 199/255, blue: 204/255)).frame(width: 4, height: 4)
                                Circle().fill(Color(red: 199/255, green: 199/255, blue: 204/255)).frame(width: 4, height: 4)
                            }
                        }
                    }

                    // Step number
                    Text("\(index + 1)")
                        .font(.custom("Poppins-Bold", size: 12))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.resvoryOrange)
                        .clipShape(Circle())

                    // Step text
                    TextField("Describe this step...", text: Binding(
                        get: { step.instruction },
                        set: { store.send(.updateStep(id: step.id, $0)) }
                    ), axis: .vertical)
                    .textFieldStyle(.plain)
                    .foregroundStyle(Color.resvoryDark)
                    .font(.custom("Poppins-Regular", size: 14))
                    .lineLimit(1...4)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Delete
                    Button { store.send(.removeStep(id: step.id)) } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.resvoryGray)
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.resvorySearchBg, lineWidth: 1)
                )
                .draggable(step.id.uuidString) {
                    // Drag preview
                    HStack(spacing: 10) {
                        Text("\(index + 1)")
                            .font(.custom("Poppins-Bold", size: 12))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Color.resvoryOrange)
                            .clipShape(Circle())
                        Text(step.instruction.isEmpty ? "Step \(index + 1)" : step.instruction)
                            .font(.custom("Poppins-Regular", size: 14))
                            .foregroundStyle(Color.resvoryDark)
                            .lineLimit(1)
                    }
                    .padding(12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
                    .frame(width: 280)
                }
                .dropDestination(for: String.self) { items, _ in
                    guard let draggedIdString = items.first,
                          let draggedId = UUID(uuidString: draggedIdString),
                          let fromIndex = store.steps.firstIndex(where: { $0.id == draggedId }),
                          let toIndex = store.steps.firstIndex(where: { $0.id == step.id }),
                          fromIndex != toIndex
                    else { return false }
                    withAnimation(.easeInOut(duration: 0.25)) {
                        store.send(.moveStep(from: IndexSet(integer: fromIndex), to: toIndex > fromIndex ? toIndex + 1 : toIndex))
                    }
                    return true
                }
            }

            // Placeholder step
            HStack(spacing: 10) {
                Text("\(store.steps.count + 1)")
                    .font(.custom("Poppins-Bold", size: 12))
                    .foregroundStyle(Color.resvoryOrange.opacity(0.4))
                    .frame(width: 24, height: 24)
                    .background(Color.resvoryOrangeBackground)
                    .clipShape(Circle())
                Text("Describe this step...")
                    .font(.custom("Poppins-Italic", size: 14))
                    .foregroundStyle(Color.resvoryOrange.opacity(0.4))
                Spacer()
            }
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                    .foregroundStyle(Color.resvoryOrange.opacity(0.2))
            )
            .onTapGesture { store.send(.addStep) }

            if let error = store.fieldErrors["steps"] {
                inlineError(error)
            }
        }
    }

    // MARK: - Ingredient Picker Bottom Sheet

    private var ingredientPickerSheet: some View {
        VStack(spacing: 0) {
            // Handle
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(red: 209/255, green: 209/255, blue: 214/255))
                .frame(width: 40, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 16)

            // Header
            HStack {
                Text("Select Ingredients")
                    .font(AppFont.poppins(.semiBold, size: 20))
                    .foregroundStyle(Color.resvoryDark)
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)

            // Search
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color.resvoryGray)

                TextField("Search ingredients...", text: Binding(
                    get: { store.ingredientSearchText },
                    set: { store.send(.ingredientSearchChanged($0)) }
                ))
                .textFieldStyle(.plain)
                .foregroundStyle(Color.resvoryDark)
                .font(.custom("Poppins-Regular", size: 14))
            }
            .padding(12)
            .padding(.horizontal, 4)
            .background(Color.resvorySearchBg)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 20)
            .padding(.bottom, 12)

            // Create New Ingredient button
            Button { store.send(.createNewIngredientTapped) } label: {
                HStack(spacing: 12) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.resvoryOrange)
                        .frame(width: 28, height: 28)
                        .background(Color.resvoryOrange.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    VStack(alignment: .leading, spacing: 1) {
                        Text("Create New Ingredient")
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundStyle(Color.resvoryOrange)
                        Text("Add an ingredient not in the list")
                            .font(.custom("Poppins-Regular", size: 11))
                            .foregroundStyle(Color.resvoryGray)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }

            Divider().padding(.horizontal, 24)

            if store.availableIngredients.isEmpty {
                Spacer()
                EmptyStateView(
                    icon: "leaf",
                    title: "No Ingredients",
                    message: "Add ingredients in the Ingredients tab first"
                )
                Spacer()
            } else {
                // Ingredient list
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(store.filteredAvailableIngredients, id: \.persistentModelID) { ingredient in
                            Button { store.send(.toggleIngredientSelection(ingredient)) } label: {
                                HStack(spacing: 12) {
                                    // Checkbox
                                    let isSelected = store.selectedIngredientIds.contains(ingredient.name)
                                    ZStack {
                                        if isSelected {
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(Color.resvoryOrange)
                                                .frame(width: 24, height: 24)
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundStyle(.white)
                                        } else {
                                            RoundedRectangle(cornerRadius: 6)
                                                .stroke(Color(red: 209/255, green: 209/255, blue: 214/255), lineWidth: 2)
                                                .frame(width: 24, height: 24)
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ingredient.name)
                                            .font(.custom("Poppins-Medium", size: 15))
                                            .foregroundStyle(Color.resvoryDark)
                                        Text("\(ingredient.category) · \(ingredient.defaultUnit)")
                                            .font(.custom("Poppins-Regular", size: 12))
                                            .foregroundStyle(Color.resvoryGray)
                                    }

                                    Spacer()
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 24)
                            }

                            Divider()
                                .padding(.horizontal, 24)
                        }
                    }
                }
            }

            // Bottom action
            VStack(spacing: 12) {
                Divider()

                Text("\(store.selectedIngredientIds.count) ingredients selected")
                    .font(.custom("Poppins-Medium", size: 13))
                    .foregroundStyle(Color.resvoryGray)

                Button { store.send(.confirmIngredientSelection) } label: {
                    Text("Add Selected")
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.resvoryOrange)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 20)
        }
        .background(Color.resvoryBackground)
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.hidden)
        .sheet(
            item: $store.scope(state: \.createIngredientForm, action: \.createIngredientForm)
        ) { formStore in
            NavigationStack {
                IngredientFormView(store: formStore)
            }
        }
    }
}

// MARK: - Step Drop Delegate

struct StepDropDelegate: DropDelegate {
    let stepId: UUID
    let steps: IdentifiedArrayOf<RecipeStepRow>
    @Binding var draggingId: UUID?
    let onMove: (IndexSet, Int) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggingId,
              draggingId != stepId,
              let fromIndex = steps.firstIndex(where: { $0.id == draggingId }),
              let toIndex = steps.firstIndex(where: { $0.id == stepId })
        else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            onMove(IndexSet(integer: fromIndex), toIndex > fromIndex ? toIndex + 1 : toIndex)
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        draggingId = nil
        return true
    }
}

#Preview {
    RecipeFormView(
        store: Store(
            initialState: RecipeFormReducer.State(
                name: "Nasi Goreng",
                description: "ini nasi goreng enak sekali loh, tidak percaya? coba saja!",
                cookTimeMinutes: 20,
                servings: 2,
                ingredients: [RecipeIngredientRow(
                    id: UUID(), name: "Ayam", quantity: 12.2, unit: "kg", category: "proteins"
                )]

            ),
            reducer: { RecipeFormReducer() }
        )
    )
}
