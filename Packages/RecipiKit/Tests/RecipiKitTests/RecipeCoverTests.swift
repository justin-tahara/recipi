import RecipiDesign
import SwiftUI
import Testing

/// Measure the actual SwiftUI layout with a vertical scroll view's proposal:
/// a phone width and unconstrained height. No network or device required.
@MainActor
struct RecipeCoverTests {
    @Test(arguments: [320, 375, 390, 430, 440], [
        CGSize(width: 1200, height: 630), // Wide recipe link preview
        CGSize(width: 400, height: 300),  // Sample library
        CGSize(width: 300, height: 500),  // Portrait
    ])
    func coverFitsPage(width: Int, photo: CGSize) throws {
        let cover = try makeCover(photo)
        let size = measure(cover, width: CGFloat(width))
        let height = min(260, CGFloat(width) * photo.height / photo.width)
        #expect(abs(size.width - CGFloat(width)) < 0.5)
        #expect(abs(size.height - height) < 0.5)
    }

    @Test(arguments: ["☆肉うどん☆", "Beef udon with scallions", "牛肉乌冬面", "牛肉烏龍麵"],
          [DynamicTypeSize.large, .accessibility5])
    func widePhotoDoesNotPushTitleOffPage(title: String, textSize: DynamicTypeSize) throws {
        let cover = try makeCover(CGSize(width: 1200, height: 630))
        let page = VStack(alignment: .leading, spacing: 0) {
            cover
            Text(title)
                .font(Theme.Fonts.pageTitle)
                .padding(.horizontal, Theme.Spacing.page)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dynamicTypeSize(textSize)
        for width: CGFloat in [320, 430] {
            #expect(abs(measure(page, width: width).width - width) < 0.5)
        }
    }

    private func makeCover(_ size: CGSize) throws -> RecipeCover {
        let context = try #require(CGContext(
            data: nil, width: Int(size.width), height: Int(size.height),
            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let image = try #require(context.makeImage())
        return RecipeCover(image: Image(decorative: image, scale: 1), size: size)
    }

    private func measure(_ view: some View, width: CGFloat) -> CGSize {
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = ProposedViewSize(width: width, height: nil)
        var size = CGSize.zero
        renderer.render { measured, _ in size = measured }
        return size
    }
}
