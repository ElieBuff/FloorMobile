//
//  PersonSizeDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a `PersonSize`: one size, as `client/{id}` lists a client's own
/// (`sizes`) and each household member's (the BFF's `clientSizeSchema`).
/// Read-only for now: setting and removing a size come with their screen.
nonisolated enum PersonSizeDTO {
    struct Response: Decodable, Sendable {
        var id: String
        var kind: String
        var system: String?
        var value: String
        var origin: String
    }
}

nonisolated extension PersonSize {
    /// Every size as the server writes it: no value is refused.
    init(dto: PersonSizeDTO.Response) {
        self.init(id: dto.id, kind: dto.kind, system: dto.system, value: dto.value, origin: dto.origin)
    }
}
