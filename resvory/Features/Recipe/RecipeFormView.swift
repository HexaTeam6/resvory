import SwiftUI
import PhotosUI
import ComposableArchitecture

struct RecipeFormView: View {
    @Bindable var store: StoreOf<RecipeFormReducer>
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showIconPicker = false

    var body: some View {
        VStack(spacing: 0) {
            formHeader

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.cardPadding) {
                    RecipeFormImageSection(
                        imageSource: store.imageSource,
                        selectedPhoto: $selectedPhoto,
                        onPhotoSelected: { store.send(.photoSelected($0)) },
                        onIconPickerTapped: { showIconPicker = true },
                        onRemoveImage: { store.send(.removeImage); selectedPhoto = nil }
                    )
                    .padding(.bottom, DS.Spacing.xs)

                    FormFieldView("Recipe Name", required: true, hasError: store.fieldErrors["name"] != nil, errorMessage: store.fieldErrors["name"]) {
                        TextField("e.g. Nasi Goreng Spesial", text: $store.name.sending(\.setName))
                            .textFieldStyle(.plain)
                            .foregroundStyle(DS.Colors.textPrimary)
                            .font(DS.Typography.input)
                            .inputStyle(hasError: store.fieldErrors["name"] != nil)
                    }

                    FormFieldView("Description") {
                        TextField("Describe your recipe...", text: $store.description.sending(\.setDescription), axis: .vertical)
                            .textFieldStyle(.plain)
                            .foregroundStyle(DS.Colors.textPrimary)
                            .font(DS.Typography.input)
                            .lineLimit(3...6)
                            .inputStyle()
                    }

                    FormFieldView("Cook Time (minutes)", required: true, hasError: store.fieldErrors["cookTime"] != nil, errorMessage: store.fieldErrors["cookTime"]) {
                        HStack(spacing: DS.Spacing.lg) {
                            IntField(placeholder: "0", value: $store.cookTimeMinutes.sending(\.setCookTime))
                                .textFieldStyle(.plain)
                                .foregroundStyle(DS.Colors.textPrimary)
                                .font(DS.Typography.input)
                                .inputStyle(hasError: store.fieldErrors["cookTime"] != nil)

                            Text("min")
                                .font(DS.Typography.bodyMedium)
                                .foregroundStyle(DS.Colors.textPrimary)
                                .padding(.horizontal, DS.Spacing.xl)
                                .padding(.vertical, DS.Spacing.cardPadding)
                                .background(DS.Colors.inputBackground)
                                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
                        }
                    }

                    FormFieldView("Servings", required: true, hasError: store.fieldErrors["servings"] != nil, errorMessage: store.fieldErrors["servings"]) {
                        HStack(spacing: DS.Spacing.lg) {
                            Button { store.send(.setServings(store.servings - 1)) } label: {
                                Image(systemName: "minus")
                                    .font(.system(size: DS.IconSize.small, weight: .semibold))
                                    .foregroundStyle(DS.Colors.textPrimary)
                                    .frame(width: DS.Size.stepper, height: DS.Size.stepper)
                                    .background(DS.Colors.inputBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.smallButton))
                            }

                            Text("\(store.servings)")
                                .font(DS.Typography.sectionTitle)
                                .foregroundStyle(DS.Colors.textPrimary)
                                .frame(minWidth: 50)
                                .padding(.vertical, DS.Spacing.md)
                                .padding(.horizontal, DS.Spacing.xl)
                                .background(DS.Colors.card)
                                .overlay(
                                    RoundedRectangle(cornerRadius: DS.Radius.card)
                                        .stroke(DS.Colors.inputBackground, lineWidth: DS.Border.inputWidth)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))

                            Button { store.send(.setServings(store.servings + 1)) } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: DS.IconSize.small, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: DS.Size.stepper, height: DS.Size.stepper)
                                    .background(DS.Colors.primary)
                                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.smallButton))
                            }

                            Text("servings")
                                .font(DS.Typography.small)
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                    }

                    RecipeFormIngredientsSection(store: store)
                    RecipeFormStepsSection(store: store)
                }
                .padding(.horizontal, DS.Spacing.pagePadding)
                .padding(.bottom, DS.Spacing.scrollBottom)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .dismissKeyboardOnTap()
        .background(DS.Colors.background)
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
            IngredientPickerSheet(store: store)
        }
        .overlay {
            if store.showDeleteSectionConfirmation {
                deleteSectionConfirmation
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: DS.Animation.defaultDuration), value: store.showDeleteSectionConfirmation)
    }

    // MARK: - Header

    private var formHeader: some View {
        FormHeaderView(
            title: store.isEditing ? "Edit Recipe" : "New Recipe",
            onBack: { dismiss() },
            onSave: { store.send(.saveTapped) }
        )
    }

    // MARK: - Delete Section Confirmation

    private var deleteSectionConfirmation: some View {
        let sectionName = store.sectionToDelete ?? ""
        let count = store.ingredients.filter { $0.section == sectionName }.count

        return ConfirmationDialogView(
            title: "Delete Section?",
            message: "Are you sure you want to delete \"\(sectionName)\"? All \(count) ingredients in this section will be removed.",
            onCancel: { store.send(.cancelDeleteSection) },
            onConfirm: { store.send(.confirmDeleteSection) }
        )
    }
}

// MARK: - Image Source Section

struct RecipeFormImageSection: View {
    let imageSource: RecipeImageSource
    @Binding var selectedPhoto: PhotosPickerItem?
    let onPhotoSelected: (Data) -> Void
    let onIconPickerTapped: () -> Void
    let onRemoveImage: () -> Void

    var body: some View {
        switch imageSource {
        case .none:
            VStack(spacing: DS.Spacing.xl) {
                HStack(spacing: DS.Spacing.lg) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        imageOptionCard(icon: "photo.on.rectangle", title: "Upload Photo", subtitle: "From gallery")
                    }
                    .onChange(of: selectedPhoto) { _, newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                onPhotoSelected(data)
                            }
                        }
                    }

                    Button(action: onIconPickerTapped) {
                        imageOptionCard(icon: "square.grid.2x2", title: "Choose Icon", subtitle: "Pick a food icon")
                    }
                }

                Text("Optional — a default icon will be used if skipped")
                    .font(DS.Typography.caption)
                    .foregroundStyle(DS.Colors.textSecondary)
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
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.largeButton))

                    Button(action: onRemoveImage) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                    }
                    .padding(DS.Spacing.sm)
                }
            }

        case let .icon(iconName):
            ZStack(alignment: .topTrailing) {
                HStack {
                    Spacer()
                    Image(systemName: iconName)
                        .font(.system(size: DS.IconSize.display))
                        .foregroundStyle(DS.Colors.primary)
                    Spacer()
                }
                .frame(height: 120)
                .background(DS.Colors.primary.opacity(DS.Opacity.subtleTint))
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.largeButton))

                Button(action: onRemoveImage) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.gray)
                }
                .padding(DS.Spacing.sm)
            }
        }
    }

    private func imageOptionCard(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: DS.Spacing.sm) {
            ZStack {
                Rectangle()
                    .fill(DS.Colors.primaryBackground)
                    .frame(width: DS.Size.stepper, height: DS.Size.stepper)
                    .cornerRadius(DS.Radius.smallButton)

                Image(systemName: icon)
                    .font(.system(size: DS.IconSize.large))
                    .foregroundStyle(DS.Colors.primary)
            }

            Text(title)
                .font(DS.Typography.bodySemiBold)
                .foregroundStyle(DS.Colors.textPrimary)

            Text(subtitle)
                .font(DS.Typography.tiny)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 120)
        .background(DS.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.largeButton))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.largeButton)
                .stroke(style: StrokeStyle(lineWidth: DS.Border.inputWidth, dash: DS.Border.dashPatternLarge))
                .foregroundStyle(DS.Colors.textSecondary.opacity(DS.Opacity.backdrop))
        )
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
        withAnimation(.easeInOut(duration: DS.Animation.fastDuration)) {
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
