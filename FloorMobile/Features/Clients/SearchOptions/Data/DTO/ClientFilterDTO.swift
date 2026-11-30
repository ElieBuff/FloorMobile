//
//  ClientFilterDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a `ClientFilter`: one entry of the
/// `clientConfiguration.filters` block of `GET setup` (`SetupDTO`).
/// Read-only: there is no `Request`.
///
/// The server also sends a filter's `key` (`"clientStatus"`,
/// `"clientSegment"`…) and a value's `code` (`"new"`, `"VIP"`, `"since"`…),
/// which the app does not read: a filter is known by its `id`, a value by its
/// `ref`.
nonisolated enum ClientFilterDTO {
    struct Response: Decodable, Sendable {
        var id: String
        var titleKey: String
        var selection: String
        /// The vocabulary field its values are generated from, e.g.
        /// `"client.segment"`, on a filter the server lists from a field;
        /// absent, or `null`, on a filter whose values are written by hand.
        var valueField: String?
        var values: [Value]
    }

    /// A value: its `ref`, and either a translation key or a label as is.
    struct Value: Decodable, Sendable {
        var ref: String
        var labelKey: String?
        var label: String?
        var parameters: [Parameter]
    }

    struct Parameter: Decodable, Sendable {
        var name: String
        var type: String
    }
}

nonisolated extension ClientFilter {
    /// `rank` is the filter's position in the block: the order the server
    /// chose.
    convenience init(dto: ClientFilterDTO.Response, rank: Int) {
        self.init(
            id: dto.id,
            titleKey: dto.titleKey,
            selectionRaw: dto.selection,
            valueFieldRaw: dto.valueField,
            rank: rank,
            values: dto.values.map(ClientFilterValue.init(dto:))
        )
    }
}

nonisolated extension ClientFilterValue {
    init(dto: ClientFilterDTO.Value) {
        self.init(
            ref: dto.ref,
            labelKey: dto.labelKey,
            label: dto.label,
            parameters: dto.parameters.map { Parameter(name: $0.name, typeRaw: $0.type) }
        )
    }
}
