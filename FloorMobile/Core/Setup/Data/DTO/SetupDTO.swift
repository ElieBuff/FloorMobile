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

    /// The Clients feature's configuration: the filters, sorts, segments and
    /// statuses the brand sets up for its lists.
    struct ClientConfiguration: Decodable, Sendable {
        /// The tenant's "My Clients" filters, in the order the screen shows
        /// them.
        var filters: [ClientFilterDTO.Response]
        /// The tenant's "My Clients" sorts, each with its position.
        var sorts: [ClientSortDTO.Response]
        /// The brand's segments, in its order, each with its tag's colours.
        var segments: [ReferenceValueDTO.Response]
        /// The statuses the brand shows (`new`, `recent`, `awaitingReply`),
        /// in its order, each with its badge's colours — empty while the
        /// brand has set none (the dev tenant so far), and from a BFF that
        /// does not send them yet: `setup` never fails for them.
        var statuses: [ReferenceValueDTO.Response]

        enum CodingKeys: String, CodingKey {
            case filters, sorts, segments, statuses
        }

        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            filters = try container.decode([ClientFilterDTO.Response].self, forKey: .filters)
            sorts = try container.decode([ClientSortDTO.Response].self, forKey: .sorts)
            segments = try container.decode([ReferenceValueDTO.Response].self, forKey: .segments)
            statuses = try container.decodeIfPresent([ReferenceValueDTO.Response].self, forKey: .statuses) ?? []
        }
    }
}
