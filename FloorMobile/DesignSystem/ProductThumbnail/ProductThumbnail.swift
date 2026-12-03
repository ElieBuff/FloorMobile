//
//  ProductThumbnail.swift
//  FloorMobile
//

import SwiftUI

/// A product picture in a tile of rounded corners, the same tile whatever the
/// picture — only what is inside it adapts (Claude Design's rule, 02/12; a
/// setting lifted too, unlike the rule — the user's choice, for one look):
/// every picture's subject is lifted out of its background (`ProductImage`)
/// and laid on the tile's colour (`OnSurface.productTile`, the mockups'
/// #ECEAE5) —
/// - clear of the picture's edge: whole, 8 % in from the edges;
/// - cut by the picture's edge — a model cut at the knees —: filling the tile;
/// - no subject to lift — a pattern, a landscape —: the picture as it is,
///   filling the tile.
///
/// The tile keeps its colour whether the picture is there or not: until it is
/// ready (`store`) — or with no URL, or a picture that cannot be had — the
/// tile alone, then the product fades in on it.
///
/// Square at a fixed `size`; with no size, as wide as it is offered, at
/// `aspectRatio` (width over height) — a tile of a grid's column. The picture
/// is asked for at the tile's size on screen, in pixels (Apple's practice):
/// nothing to pass, the tile reads its own.
struct ProductThumbnail: View {
    let url: URL?
    var size: CGFloat? = 76
    /// Its width over its height, when it has no fixed size.
    var aspectRatio: CGFloat = 1
    var cornerRadius: CGFloat = AppRadius.medium
    /// What VoiceOver announces. `nil` — the default — hides the image, which is
    /// right wherever the text beside it already names the product; a thumbnail
    /// standing on its own passes a label so it is not skipped.
    var label: String? = nil

    /// The products' pictures, each lifted once, shared by every tile.
    private static let store = ImageStore { ProductImage(lifting: $0) }

    @State private var image: ProductImage?
    /// The tile's size on screen, once laid out — a grid's tile only knows its
    /// width then.
    @State private var tileSize: CGSize?
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// What the tile loads: its picture, at its longest side in pixels.
    private struct Request: Equatable {
        let url: URL?
        let maxPixelSize: Int?
    }

    var body: some View {
        // The shape first, the picture laid over it: a filled picture never
        // sets the tile's size.
        Color(.OnSurface.productTile)
            .frame(width: size, height: size)
            .aspectRatio(aspectRatio, contentMode: .fit)
            .overlay {
                if let image {
                    picture(image)
                        .transition(.opacity)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .onGeometryChange(for: CGSize.self) { $0.size } action: { tileSize = $0 }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: image == nil)
            // Loaded again when the tile changes size — the picture shown
            // stays until the new one is ready.
            .task(id: Request(url: url, maxPixelSize: maxPixelSize)) {
                guard let url, let maxPixelSize else {
                    image = nil
                    return
                }
                image = await Self.store.image(for: url, maxPixelSize: maxPixelSize)
            }
            .accessibilityLabel(label ?? "")
            .accessibilityHidden(label == nil)
    }

    /// The tile's longest side in pixels; `nil` until it is laid out.
    private var maxPixelSize: Int? {
        guard let tileSize, tileSize.width > 0, tileSize.height > 0 else { return nil }
        return Int((max(tileSize.width, tileSize.height) * displayScale).rounded(.up))
    }

    /// The picture as its kind wants it, on the tile.
    @ViewBuilder
    private func picture(_ image: ProductImage) -> some View {
        let picture = Image(decorative: image.image, scale: 1).resizable()
        if image.showsWhole {
            picture
                .scaledToFit()
                // 8 % in from each edge.
                .scaleEffect(0.84)
        } else {
            picture.scaledToFill()
        }
    }
}

// MARK: - Previews

// The brand's pictures as the dev server serves them: a packshot shown
// whole, a model cut by the edge filling the tile, then none.
#Preview {
    HStack(spacing: 16) {
        ProductThumbnail(url: URL(string: "https://cdn.shopify.com/s/files/1/0820/0640/9464/files/AVYNAnavy1.png"))
        ProductThumbnail(url: URL(string: "https://cdn.shopify.com/s/files/1/0820/0640/9464/files/Alaric.jpg"))
        ProductThumbnail(url: nil)
    }
    .padding(40)
    .background(Color.white)
}
