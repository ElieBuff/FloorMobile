//
//  ProductSpec.swift
//  FloorMobile
//

import Foundation

/// One trait of the variant a client wants — its colour, its size —, as
/// `client/{id}` writes it on a line of their wishlist or waitlist
/// (`ClientWishlist.Item.spec`, `ClientWaitlist.Item.spec`): `color` /
/// `cherry-red`, `size` / `S`. Kept as the server writes it, in text: a
/// trait a later server adds passes as it is. A plain value, never stored.
nonisolated struct ProductSpec: Sendable, Equatable {
    /// What the trait is: `color`, `size` today.
    let key: String
    /// Its value, as the brand's catalogue names it.
    let value: String
}
