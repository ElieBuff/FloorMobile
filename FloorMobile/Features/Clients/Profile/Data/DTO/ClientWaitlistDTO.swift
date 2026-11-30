//
//  ClientWaitlistDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a `ClientWaitlist`: the `waitlist` of `client/{id}`, a list of lines
/// in the BFF's `clientInterestSchema` — the wishlist's shape too, decoded by
/// its own DTO (`ClientWishlistDTO`): the two lists are two models. Read-only
/// for now: adding and removing a line come with their screen.
nonisolated enum ClientWaitlistDTO {
    /// One line of the list.
    struct Item: Decodable, Sendable {
        var id: String
        var product: Product
        /// `nil` when any of the product will do.
        var variant: Product?
        var imageUrl: String?
        var source: String
        var availability: String
        var inStockSince: Date?
        var createdAt: Date
    }

    /// A product, or one of its variants: its id at the brand and its name.
    struct Product: Decodable, Sendable {
        var externalId: String
        var name: String
    }
}

nonisolated extension ClientWaitlist {
    /// The lines in the server's order, the most recently added first.
    init(dto: [ClientWaitlistDTO.Item]) {
        self.init(items: dto.map(Item.init(dto:)))
    }
}

nonisolated extension ClientWaitlist.Item {
    init(dto: ClientWaitlistDTO.Item) {
        self.init(
            id: dto.id,
            productExternalId: dto.product.externalId,
            productName: dto.product.name,
            variantExternalId: dto.variant?.externalId,
            variantName: dto.variant?.name,
            imageURL: dto.imageUrl.flatMap(URL.init(string:)),
            origin: dto.source,
            availability: dto.availability,
            inStockSince: dto.inStockSince,
            addedAt: dto.createdAt
        )
    }
}
