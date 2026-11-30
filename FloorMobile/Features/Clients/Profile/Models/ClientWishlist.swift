//
//  ClientWishlist.swift
//  FloorMobile
//

import Foundation

/// One client's wishlist: what they would like, the most recently added
/// first — a line a product. `client/{id}` sends it beside the card, so it
/// comes with the details, in the same answer (`ClientProfile.wishlist`); a
/// plain value, never stored. On made-up data while the profile is rebuilt
/// (`ClientProfileSample`): nothing decodes it yet.
///
/// Its own type, apart from the waitlist's, though both are lists of products
/// today: their lines will tell different things (the user's decision,
/// 26/11).
nonisolated struct ClientWishlist: Sendable, Equatable {
    /// The lines, the most recently added first.
    let items: [Item]

    /// A product on the wishlist: the line's id — what taking it off the
    /// list takes — and its product. Its variant, image and dates come with
    /// the section that shows them.
    nonisolated struct Item: Identifiable, Sendable, Equatable {
        let id: String
        /// The product's name, e.g. "Gabardine Harrington Jacket".
        let productName: String
    }
}
