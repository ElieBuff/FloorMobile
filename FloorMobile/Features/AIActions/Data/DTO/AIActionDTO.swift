//
//  AIActionDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of an AI action. Read-only: the app never writes one back, so
/// there is no `Request`.
nonisolated enum AIActionDTO {
    /// An AI action exactly as the API serves it: the nested people and
    /// product objects are flattened into the local model.
    struct Response: Decodable {
        var id: String
        var agentKey: String
        var type: String
        var title: String
        var reason: String
        var status: String
        var createdAt: Date
        var displayAt: Date?
        var eventDate: Date?
        var expiresAt: Date?
        var rejectedAt: Date?
        var rejectReason: String?
        var confidence: Double?
        /// The uppercase tag shown on the Home card; not sent by every agent.
        var categoryLabel: String?
        var client: ClientSnapshotDTO?
        var salesAssociate: SalesAssociateSnapshotDTO?
        /// The product a recommendation concerns, when it concerns one.
        var product: Product?

        struct Product: Decodable {
            var name: String?
            var size: String?
            var price: Decimal?
            var currencyCode: String?
            var imageURL: URL?
        }
    }
}

nonisolated extension AIAction {
    /// Maps the DTO into the local model, flattening the nested
    /// people and product.
    convenience init(dto: AIActionDTO.Response) {
        self.init(
            id: dto.id,
            agentKey: dto.agentKey,
            type: dto.type,
            title: dto.title,
            reason: dto.reason,
            statusRaw: dto.status,
            createdAt: dto.createdAt,
            displayAt: dto.displayAt,
            eventDate: dto.eventDate,
            expiresAt: dto.expiresAt,
            rejectedAt: dto.rejectedAt,
            rejectReason: dto.rejectReason,
            confidence: dto.confidence,
            client: dto.client.map(ClientSnapshot.init(dto:)),
            salesAssociate: dto.salesAssociate.map(SalesAssociateSnapshot.init(dto:)),
            categoryLabel: dto.categoryLabel,
            productName: dto.product?.name,
            productSize: dto.product?.size,
            productPrice: dto.product?.price,
            productCurrencyCode: dto.product?.currencyCode,
            productImageURL: dto.product?.imageURL
        )
    }
}
