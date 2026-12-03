//
//  ClientWaitlist.swift
//  FloorMobile
//

import Foundation

/// One client's waitlist: what they wait for to come in, the most recently
/// added first — a line a product. `client/{id}` sends it beside the card, in
/// the same answer (`ClientProfile.Details.waitlist`); a plain value, never
/// stored.
///
/// Its own type, apart from the wishlist's, though both are lists of products
/// in the same shape today: their lines will tell different things (the
/// user's decision, 26/11).
nonisolated struct ClientWaitlist: Sendable, Equatable {
    /// The lines, the most recently added first.
    let items: [Item]

    /// A product on the waitlist.
    nonisolated struct Item: Identifiable, Sendable, Equatable {
        /// What taking it off the list takes.
        let id: String
        /// The product's id at the brand.
        let productId: String
        /// The variant awaited, by its id at the brand; `nil` when any of the
        /// product will do.
        let variantId: String?
        /// The product's name, e.g. "Kensington Heritage Trench Coat".
        let productName: String
        /// The variant's first image, else the product's; `nil` without one.
        let imageURL: URL?
        /// What the variant is — its colour, its size —, in the server's
        /// order; empty when any of the product will do.
        let spec: [ProductSpec]
        /// Who put it there: `manual`, an associate for the client, or `ai`,
        /// Tolby from their notes and messages — kept as the server writes it.
        let origin: String
        /// Where it stands in the client's store — `in_stock`, `waiting`,
        /// `not_in_size` (another size is in stock), `no_store` (they have
        /// none) today —, kept as the server writes it.
        let availability: String
        /// When it came in stock in their store; `nil` while it is not.
        let inStockSince: Date?
        /// When it was put on the list.
        let addedAt: Date
    }
}
