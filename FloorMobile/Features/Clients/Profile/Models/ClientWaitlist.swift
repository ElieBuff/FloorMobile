//
//  ClientWaitlist.swift
//  FloorMobile
//

import Foundation

/// One client's waitlist: what they wait for to come in, the most recently
/// added first — a line a product. `client/{id}` sends it beside the card, so
/// it comes with the details, in the same answer (`ClientProfile.waitlist`);
/// a plain value, never stored. On made-up data while the profile is rebuilt
/// (`ClientProfileSample`): nothing decodes it yet.
///
/// Its own type, apart from the wishlist's, though both are lists of products
/// today: their lines will tell different things (the user's decision,
/// 26/11).
nonisolated struct ClientWaitlist: Sendable, Equatable {
    /// The lines, the most recently added first.
    let items: [Item]

    /// A product on the waitlist: the line's id — what taking it off the
    /// list takes — and its product. Its variant, its place in line and when
    /// it arrived come with the section that shows them.
    nonisolated struct Item: Identifiable, Sendable, Equatable {
        let id: String
        /// The product's name, e.g. "Kensington Heritage Trench Coat".
        let productName: String
    }
}
