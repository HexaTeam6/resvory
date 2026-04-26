import SwiftUI

struct RecipeImageView: View {
    let photoData: Data?
    let iconName: String?
    let size: CGFloat

    init(photoData: Data? = nil, iconName: String? = nil, size: CGFloat = 60) {
        self.photoData = photoData
        self.iconName = iconName
        self.size = size
    }

    var body: some View {
        Group {
            if let photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else if let iconName, !iconName.isEmpty {
                Image(systemName: iconName)
                    .font(.system(size: size * 0.4))
                    .foregroundStyle(DS.Colors.primary)
            } else {
                Image(systemName: "fork.knife")
                    .font(.system(size: size * 0.4))
                    .foregroundStyle(.gray.opacity(0.5))
            }
        }
        .frame(width: size, height: size)
        .background(DS.Colors.primary.opacity(DS.Opacity.subtleTint))
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
    }
}
