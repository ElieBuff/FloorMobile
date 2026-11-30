//
//  SetupDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of `GET setup`: configuration, never data, one block per
/// subject — all kept by `SetupService`. Read-only: there is no `Request`.
nonisolated enum SetupDTO {
    struct Response: Decodable, Sendable {
        /// The values of the app's pickers, entity → field → values, decoded
        /// by `EnumsDTO`.
        var enums: EnumsDTO.Response
        /// What the brand sets up for its clients' screens, never a client.
        var clientConfiguration: ClientConfiguration
        /// `nil` only if the associate's record went between the token's
        /// check and this read.
        var salesAssociate: SalesAssociate?
    }

    /// The connected associate's block: the shared projection every response
    /// embeds an associate with — their language included — plus their main
    /// store.
    struct SalesAssociate: Decodable, Sendable {
        /// Who they are, read with the shared fragment off the same object.
        var snapshot: SalesAssociateSnapshotDTO
        /// Their main store, in the shape a client's store comes in; `nil`
        /// without one.
        var primaryStore: StoreSnapshotDTO?

        private enum CodingKeys: String, CodingKey {
            case primaryStore
        }

        init(from decoder: any Decoder) throws {
            snapshot = try SalesAssociateSnapshotDTO(from: decoder)
            let container = try decoder.container(keyedBy: CodingKeys.self)
            primaryStore = try container.decodeIfPresent(StoreSnapshotDTO.self, forKey: .primaryStore)
        }
    }

    /// The Clients feature's configuration: the filters, sorts and segments
    /// the brand sets up for its lists. The block also carries `statuses`, the
    /// statuses the brand shows (`new`, `recent`, `awaitingReply`) with their
    /// badge's colours, as `segments` has — empty while the brand has set
    /// none (the dev tenant so far): not read until a screen shows a
    /// client's status.
    struct ClientConfiguration: Decodable, Sendable {
        /// The tenant's "My Clients" filters, in the order the screen shows
        /// them.
        var filters: [ClientFilterDTO.Response]
        /// The tenant's "My Clients" sorts, each with its position.
        var sorts: [ClientSortDTO.Response]
        /// The brand's segments, in its order, each with its tag's colours.
        var segments: [ClientSegmentDTO.Response]
    }
}
