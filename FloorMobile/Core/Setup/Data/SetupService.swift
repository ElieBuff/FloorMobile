//
//  SetupService.swift
//  FloorMobile
//

import Foundation
import SwiftData

/// Keeps the app's configuration — what `GET setup` serves: the field
/// vocabulary and the brand's segments and statuses (`FieldValue`), the
/// tenant's "My Clients" filters and sorts (`ClientFilter`, `ClientSort`)
/// in SwiftData — and hands back the associate signed in and their store,
/// which `AppSession` carries. A `@ModelActor`, like the other services, so
/// its writes run off the main actor.
@ModelActor
actor SetupService {

    /// Asks for the configuration and saves each block in place of the stored
    /// one, every time (`ModelContext.replace`).
    ///
    /// This sync holds the first frame back: `RootView` keeps the loading
    /// screen up until it returns. Rewriting the whole configuration, a
    /// hundred-odd rows, costs a few milliseconds (100 rows took 7.2 ms,
    /// `ModelContext.replace`, measured 15/11), next to the request itself.
    /// A failed request leaves the previous configuration untouched: nothing
    /// is replaced before the whole of it is in hand.
    ///
    /// Returns the associate signed in — their language included — and their
    /// store, for the session to carry; `nil` when the server sent no
    /// associate.
    @discardableResult
    func synchronize(using client: APIClient) async throws -> (associate: SalesAssociateSnapshot, store: StoreSnapshot?)? {
        let setup: SetupDTO.Response = try await client.send(.setup())
        try saveValues(setup)
        try saveFilters(setup.clientConfiguration.filters)
        try saveSorts(setup.clientConfiguration.sorts)
        return setup.salesAssociate.map {
            (SalesAssociateSnapshot(dto: $0.snapshot), $0.primaryStore.map(StoreSnapshot.init(dto:)))
        }
    }

    // MARK: - Blocks

    /// The vocabulary, the segments and the statuses, written together: one
    /// table, so one replacement — a block written alone would wipe the
    /// others. The segments' and the statuses' rank is their place in their
    /// block, the brand's order.
    private func saveValues(_ setup: SetupDTO.Response) throws {
        let vocabulary = EnumsDTO.rows(from: setup.enums).map(FieldValue.init(dto:))
        let segments = setup.clientConfiguration.segments.enumerated().map {
            FieldValue(dto: $1, key: .clientSegment, rank: $0)
        }
        let statuses = setup.clientConfiguration.statuses.enumerated().map {
            FieldValue(dto: $1, key: .clientStatus, rank: $0)
        }
        try modelContext.replace(with: vocabulary + segments + statuses)
    }

    /// The filters' rank is their place in the block.
    private func saveFilters(_ filters: [ClientFilterDTO.Response]) throws {
        try modelContext.replace(with: filters.enumerated().map { ClientFilter(dto: $1, rank: $0) })
    }

    /// The sorts' rank is the server's `position`, whatever order the block
    /// lists them in.
    private func saveSorts(_ sorts: [ClientSortDTO.Response]) throws {
        try modelContext.replace(with: sorts.map(ClientSort.init(dto:)))
    }
}
