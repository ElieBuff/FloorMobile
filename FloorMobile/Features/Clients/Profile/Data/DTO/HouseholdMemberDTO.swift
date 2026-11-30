//
//  HouseholdMemberDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a `HouseholdMember`: one member of a client's household, as
/// `client/{id}` lists them (`household`, the BFF's `householdMemberSchema`),
/// their own card when they are a client too, and their rows in the shapes of
/// the client's own. Read-only for now: adding, replacing and removing a
/// member come with their screen.
nonisolated enum HouseholdMemberDTO {
    struct Response: Decodable, Sendable {
        var id: String
        var relation: String
        var firstName: String?
        var linkedClient: ClientItemDTO.Response?
        var origin: String
        var version: Int
        var dates: [PersonDateDTO.Response]
        var sizes: [PersonSizeDTO.Response]
        var preferences: [PersonPreferenceDTO.Response]
    }
}

nonisolated extension HouseholdMember {
    /// The member as the server writes them; a date the app cannot read is
    /// left out (`PersonDate.init?(dto:)`).
    init(dto: HouseholdMemberDTO.Response) {
        self.init(
            id: dto.id,
            relation: dto.relation,
            firstName: dto.firstName,
            linkedClient: dto.linkedClient.map(ClientItem.init(dto:)),
            origin: dto.origin,
            version: dto.version,
            dates: dto.dates.compactMap(PersonDate.init(dto:)),
            sizes: dto.sizes.map(PersonSize.init(dto:)),
            preferences: dto.preferences.map(PersonPreference.init(dto:))
        )
    }
}
