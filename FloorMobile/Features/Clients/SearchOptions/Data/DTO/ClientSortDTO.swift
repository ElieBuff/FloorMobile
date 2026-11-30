//
//  ClientSortDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a `ClientSort`: one entry of the `clientConfiguration.sorts`
/// block of `GET setup` (`SetupDTO`). Read-only: there is no `Request`.
nonisolated enum ClientSortDTO {
    struct Response: Decodable, Sendable {
        var value: String
        var labelKey: String
        var direction: String
        var isDefault: Bool
        var position: Int
    }
}

nonisolated extension ClientSort {
    /// The server's `position` becomes the rank the screen orders by.
    convenience init(dto: ClientSortDTO.Response) {
        self.init(
            value: dto.value,
            labelKey: dto.labelKey,
            directionRaw: dto.direction,
            isDefault: dto.isDefault,
            rank: dto.position
        )
    }
}
