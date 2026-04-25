import SwiftUI

struct IconPickerView: View {
    let onSelect: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    private let foodIcons: [String] = [
        "fork.knife", "cup.and.saucer.fill", "mug.fill",
        "takeoutbag.and.cup.and.straw.fill", "birthday.cake.fill",
        "carrot.fill", "fish.fill", "leaf.fill",
        "flame.fill", "frying.pan.fill", "oven.fill",
        "refrigerator.fill", "basket.fill", "cart.fill",
        "drop.fill", "snowflake", "sun.max.fill",
        "star.fill", "heart.fill", "bolt.fill"
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 4)

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(foodIcons, id: \.self) { icon in
                        Button {
                            onSelect(icon)
                            dismiss()
                        } label: {
                            Image(systemName: icon)
                                .font(.system(size: 32))
                                .foregroundStyle(Color.resvoryOrange)
                                .frame(width: 70, height: 70)
                                .background(Color.resvoryOrange.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("Choose Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
