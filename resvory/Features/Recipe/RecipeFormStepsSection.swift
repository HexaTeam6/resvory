import SwiftUI
import ComposableArchitecture

struct RecipeFormStepsSection: View {
    @Bindable var store: StoreOf<RecipeFormReducer>

    private var hasError: Bool { store.fieldErrors["steps"] != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                HStack(spacing: DS.Spacing.xxs) {
                    Text("Cooking Steps")
                        .font(DS.Typography.label)
                        .foregroundStyle(hasError ? DS.Colors.danger : DS.Colors.textPrimary)
                    Text("*")
                        .font(DS.Typography.label)
                        .foregroundStyle(hasError ? DS.Colors.danger : DS.Colors.primary)
                }
                Spacer()
            }

            ForEach(Array(store.steps.enumerated()), id: \.element.id) { index, step in
                StepRowView(index: index, step: step, store: store)
            }

            // Placeholder step
            DashedPlaceholderRow(icon: "plus.circle.fill", text: "Describe this step...") {
                store.send(.addStep)
            }
            .overlay(alignment: .leading) {
                Text("\(store.steps.count + 1)")
                    .font(.custom("Poppins-Bold", size: 12))
                    .foregroundStyle(DS.Colors.primary.opacity(DS.Opacity.placeholder))
                    .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
                    .background(DS.Colors.primaryBackground)
                    .clipShape(Circle())
                    .padding(.leading, DS.Spacing.lg)
            }

            if let error = store.fieldErrors["steps"] {
                InlineErrorView(message: error)
            }
        }
    }
}

// MARK: - Step Row View

struct StepRowView: View {
    let index: Int
    let step: RecipeStepRow
    @Bindable var store: StoreOf<RecipeFormReducer>

    var body: some View {
        HStack(alignment: .center, spacing: DS.Spacing.md) {
            // 6-dot drag grip
            VStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack(spacing: DS.Spacing.xxs) {
                        Circle().fill(DS.Colors.textPlaceholder).frame(width: 4, height: 4)
                        Circle().fill(DS.Colors.textPlaceholder).frame(width: 4, height: 4)
                    }
                }
            }

            // Step number
            Text("\(index + 1)")
                .font(.custom("Poppins-Bold", size: 12))
                .foregroundStyle(.white)
                .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
                .background(DS.Colors.primary)
                .clipShape(Circle())

            // Step text
            TextField("Describe this step...", text: Binding(
                get: { step.instruction },
                set: { store.send(.updateStep(id: step.id, $0)) }
            ), axis: .vertical)
            .textFieldStyle(.plain)
            .foregroundStyle(DS.Colors.textPrimary)
            .font(DS.Typography.body)
            .lineLimit(1...4)
            .frame(maxWidth: .infinity, alignment: .leading)

            // Delete
            Button { store.send(.removeStep(id: step.id)) } label: {
                Image(systemName: "xmark")
                    .font(.system(size: DS.IconSize.tiny))
                    .foregroundStyle(DS.Colors.textSecondary)
                    .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
            }
            .buttonStyle(.plain)
        }
        .padding(DS.Spacing.cardPadding)
        .cardStyle()
        .draggable(step.id.uuidString) {
            HStack(spacing: DS.Spacing.md) {
                Text("\(index + 1)")
                    .font(.custom("Poppins-Bold", size: 12))
                    .foregroundStyle(.white)
                    .frame(width: DS.Size.checkbox, height: DS.Size.checkbox)
                    .background(DS.Colors.primary)
                    .clipShape(Circle())
                Text(step.instruction.isEmpty ? "Step \(index + 1)" : step.instruction)
                    .font(DS.Typography.body)
                    .foregroundStyle(DS.Colors.textPrimary)
                    .lineLimit(1)
            }
            .padding(DS.Spacing.lg)
            .background(DS.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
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
            withAnimation(.easeInOut(duration: DS.Animation.defaultDuration)) {
                store.send(.moveStep(from: IndexSet(integer: fromIndex), to: toIndex > fromIndex ? toIndex + 1 : toIndex))
            }
            return true
        }
    }
}
