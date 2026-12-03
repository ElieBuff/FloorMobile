//
//  ProductImage.swift
//  FloorMobile
//

import CoreGraphics

/// A product picture ready for its tile (`ProductThumbnail`): its subject
/// lifted out of its background, and how to lay it.
nonisolated struct ProductImage: Sendable {
    let image: CGImage
    /// Whether the product is shown whole, on the tile: lifted out of its
    /// background and clear of the picture's edge. Otherwise the picture fills
    /// the tile.
    let showsWhole: Bool

    /// `image` with its subject lifted out of its background
    /// (`CGImage.liftingSubject`) — the work `ProductThumbnail.store` does
    /// once per picture.
    init(lifting image: CGImage) {
        guard let lifted = image.liftingSubject() else {
            // No subject to lift — a pattern, a landscape —: as it is.
            self.image = image
            showsWhole = false
            return
        }
        // On the tile's colour: whole when clear of the edge; filling the tile
        // when the edge cuts it — a model cut at the knees, shown whole, would
        // end in mid-air.
        self.image = lifted.image
        showsWhole = !lifted.touchesEdge
    }
}
