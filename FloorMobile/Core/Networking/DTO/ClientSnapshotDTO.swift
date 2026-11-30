//
//  ClientSnapshotDTO.swift
//  FloorMobile
//

import Foundation

/// Shared DTO fragment: a client as Floor endpoints embed them in another
/// object — an agenda item, an AI action. A plain struct, like
/// `StoreSnapshotDTO`: no endpoint serves it on its own. Mapped to `ClientSnapshot` by `init(dto:)`.
nonisolated struct ClientSnapshotDTO: Decodable, Sendable {
    var id: String?
    var externalId: String?
    var firstName: String?
    var lastName: String?
    var segment: String?
    var metrics: Metrics?

    struct Metrics: Decodable, Sendable {
        var totalSpent12M: Decimal?
        var totalSpentLifetime: Decimal?
    }
}
