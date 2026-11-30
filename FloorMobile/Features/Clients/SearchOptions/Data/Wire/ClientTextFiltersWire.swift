//
//  ClientTextFiltersWire.swift
//  FloorMobile
//

import Foundation

/// Wire format of `ClientTextFilters`: the filters a sentence comes back as
/// from `client/text-filters`. Read-only: the sentence goes as a one-field
/// dictionary (`Endpoint.clientTextFilters`), with nothing to map.
nonisolated enum ClientTextFiltersWire {
    /// `{ "filters", "notUnderstood" }`, both always there.
    struct Response: Decodable, Sendable {
        var filters: [Filter]
        var notUnderstood: [String]
    }

    /// `{ "label", "filter" }`: the filter's words, and its condition in the
    /// filter language (FloorPlatform's `condition.schema.ts`), kept whole.
    struct Filter: Decodable, Sendable {
        var label: String
        var filter: JSONValue
    }
}

nonisolated extension ClientTextFilters {
    /// Each filter keeps its words and its condition together: the server's
    /// `filter` becomes the filter's `condition`.
    init(wire: ClientTextFiltersWire.Response) {
        self.init(
            filters: wire.filters.map { ClientTextFilter(label: $0.label, condition: $0.filter) },
            notUnderstood: wire.notUnderstood
        )
    }
}
