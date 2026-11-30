//
//  PersonPreferenceDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a `PersonPreference`: one taste, as `client/{id}` lists a client's
/// own (`preferences`) and each household member's (the BFF's
/// `clientPreferenceSchema`). Read-only for now: adding and removing a taste
/// come with their screen.
nonisolated enum PersonPreferenceDTO {
    struct Response: Decodable, Sendable {
        var id: String
        var axis: String
        var value: String?
        var polarity: String
        var text: String?
        var origin: String
    }
}

nonisolated extension PersonPreference {
    /// Every taste as the server writes it: no value is refused.
    init(dto: PersonPreferenceDTO.Response) {
        self.init(
            id: dto.id, axis: dto.axis, value: dto.value, polarity: dto.polarity, text: dto.text, origin: dto.origin
        )
    }
}
