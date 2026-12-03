//
//  ClientProfileDetailsDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of `ClientProfile.Details`: what `client/{id}` serves — the client's
/// card (`ClientItemDTO.Response`, the one every client route sends) and,
/// beside its keys, their tastes, sizes, dates, household, wishlist,
/// waitlist, latest transactions and latest notes (the BFF's
/// `clientProfileResponseSchema`). Read-only.
///
/// The eight parts are always there in this answer, and in no other: a BFF
/// that does not send them yet fails the decoding (skill `release`).
nonisolated enum ClientProfileDetailsDTO {
    struct Response: Decodable, Sendable {
        /// The card, read off the same object as the parts beside it.
        var card: ClientItemDTO.Response
        var preferences: [PersonPreferenceDTO.Response]
        var sizes: [PersonSizeDTO.Response]
        var dates: [PersonDateDTO.Response]
        var household: [HouseholdMemberDTO.Response]
        var wishlist: [ClientWishlistDTO.Item]
        var waitlist: [ClientWaitlistDTO.Item]
        var transactions: ClientTransactionsDTO.Response
        var notes: ClientNotesDTO.Response

        private enum CodingKeys: String, CodingKey {
            case preferences, sizes, dates, household, wishlist, waitlist, transactions, notes
        }

        init(from decoder: any Decoder) throws {
            card = try ClientItemDTO.Response(from: decoder)
            let container = try decoder.container(keyedBy: CodingKeys.self)
            preferences = try container.decode([PersonPreferenceDTO.Response].self, forKey: .preferences)
            sizes = try container.decode([PersonSizeDTO.Response].self, forKey: .sizes)
            dates = try container.decode([PersonDateDTO.Response].self, forKey: .dates)
            household = try container.decode([HouseholdMemberDTO.Response].self, forKey: .household)
            wishlist = try container.decode([ClientWishlistDTO.Item].self, forKey: .wishlist)
            waitlist = try container.decode([ClientWaitlistDTO.Item].self, forKey: .waitlist)
            transactions = try container.decode(ClientTransactionsDTO.Response.self, forKey: .transactions)
            notes = try container.decode(ClientNotesDTO.Response.self, forKey: .notes)
        }
    }
}

nonisolated extension ClientProfile.Details {
    /// Every part in the server's order; a date the app cannot read is left
    /// out (`PersonDate.init?(dto:)`).
    init(dto: ClientProfileDetailsDTO.Response) {
        self.init(
            client: ClientItem(dto: dto.card),
            preferences: dto.preferences.map(PersonPreference.init(dto:)),
            sizes: dto.sizes.map(PersonSize.init(dto:)),
            dates: dto.dates.compactMap(PersonDate.init(dto:)),
            household: dto.household.map(HouseholdMember.init(dto:)),
            wishlist: ClientWishlist(dto: dto.wishlist),
            waitlist: ClientWaitlist(dto: dto.waitlist),
            transactions: ClientTransactions(dto: dto.transactions),
            notes: ClientNotes(dto: dto.notes)
        )
    }
}
