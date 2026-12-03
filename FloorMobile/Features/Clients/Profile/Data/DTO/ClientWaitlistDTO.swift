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
        var source: String
        var availability: String
        var inStockSince: Date?
        var createdAt: Date
    }

    /// The product awaited, or the one variant of it.
    struct Product: Decodable, Sendable {
        var productId: String
        /// `nil` when any of the product will do.
        var variantId: String?
        var productName: String
        var imageUrl: String?
        /// The variant's traits; empty without a variant.
        var spec: [Spec]
    }

    /// One trait of the variant: `color` / `old-pink`.
    struct Spec: Decodable, Sendable {
        var key: String
        var value: String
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
            productId: dto.product.productId,
            variantId: dto.product.variantId,
            productName: dto.product.productName,
            imageURL: dto.product.imageUrl.flatMap(URL.init(string:)),
            spec: dto.product.spec.map { ProductSpec(key: $0.key, value: $0.value) },
            origin: dto.source,
            availability: dto.availability,
            inStockSince: dto.inStockSince,
            addedAt: dto.createdAt
        )
    }
}
