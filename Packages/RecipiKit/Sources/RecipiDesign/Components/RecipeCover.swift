import SwiftUI

/// The page sets the width. Show a wide link preview edge to edge, but
/// cap the height of taller photos to leave room for the recipe title.
public struct RecipeCover: View {
    private let image: Image
    private let aspectRatio: CGFloat

    public init(image: Image, size: CGSize) {
        self.image = image
        self.aspectRatio = size.width > 0 && size.height > 0 ? size.width / size.height : 1
    }

    public var body: some View {
        // An aspect-fill image can report more than the proposed width.
        // Only the overlay may overflow, so it can't widen the ScrollView.
        Color.clear
            .aspectRatio(aspectRatio, contentMode: .fit)
            .frame(minWidth: 0, maxWidth: .infinity, maxHeight: 260)
            .overlay { image.resizable().scaledToFill() }
            .clipped()
    }
}
