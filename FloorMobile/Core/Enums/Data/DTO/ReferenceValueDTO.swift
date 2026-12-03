//
//  ReferenceValueDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a value the brand styles: one entry of the `segments` or the
/// `statuses` of `clientConfiguration` in `GET setup` (`SetupDTO`) — both
/// read by the same server function (`readShownReferenceList`), hence the
/// server's name. Read-only: there is no `Request`.
nonisolated enum ReferenceValueDTO {
    struct Response: Decodable, Sendable {
        /// As a client writes it, case included: their `segment`, one of
        /// their `statuses`.
        var code: String
        var style: Style
    }

    /// The tag's colours, each `#RRGGBB` or `#RRGGBBAA` (opacity last). The
    /// server sends `{}`, both colours absent, for a value the console has
    /// not saved yet. Its migration leaves every brand that way until an
    /// admin saves its values.
    struct Style: Decodable, Sendable {
        var backgroundColor: String?
        var textColor: String?
    }
}

nonisolated extension FieldValue {
    /// A value of `key`; the rank is its place in its block, since the
    /// server lists the values in the brand's order.
    convenience init(dto: ReferenceValueDTO.Response, key: Key, rank: Int) {
        self.init(
            entityName: key.entityName,
            field: key.field,
            value: dto.code,
            rank: rank,
            backgroundColorHex: dto.style.backgroundColor,
            textColorHex: dto.style.textColor
        )
    }
}
