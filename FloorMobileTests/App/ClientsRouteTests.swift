//
//  ClientsRouteTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

@Suite("ClientsRoute")
struct ClientsRouteTests {

    /// The row a list showed, carried along to the profile — complete, as one
    /// of the associate's own clients: its address and consents travel too.
    private static let clientCard = ClientItem(
        id: "client-1", firstName: "Alice", lastName: "Martinez", segment: "VIC",
        storeCode: "store-1", storeName: "Regent Street",
        salesAssociateExternalId: "sa-1", salesAssociateName: "Elie Buff",
        primaryEmail: "alice@example.com", salutation: "misses",
        address: ClientItem.Address(street: "12 Rue Royale", postalCode: "75008", city: "Paris", state: nil, country: "FR"),
        preferredLanguage: "fr",
        optIns: ClientItem.OptIns(email: true, directMessage: false, call: true, wechat: false, line: false)
    )

    @Test("Routes are equal when they carry the same id and the same card, so the stack can diff them")
    func equality() {
        #expect(ClientsRoute.profile(id: "client-1") == ClientsRoute.profile(id: "client-1"))
        #expect(ClientsRoute.profile(id: "client-1") != ClientsRoute.profile(id: "client-2"))
        #expect(
            ClientsRoute.profile(id: "client-1", clientCard: Self.clientCard)
                == ClientsRoute.profile(id: "client-1", clientCard: Self.clientCard)
        )
        #expect(ClientsRoute.profile(id: "client-1", clientCard: Self.clientCard) != ClientsRoute.profile(id: "client-1"))
    }

    @Test("A route round-trips through Codable, keeping its id — the basis for state restoration and deep links")
    func codableRoundTrip() throws {
        let route = ClientsRoute.profile(id: "client-1")
        let data = try JSONEncoder().encode(route)
        let decoded = try JSONDecoder().decode(ClientsRoute.self, from: data)
        #expect(decoded == route)
    }

    @Test("A route round-trips through Codable with the card it carries")
    func codableRoundTripWithCard() throws {
        let route = ClientsRoute.profile(id: "client-1", clientCard: Self.clientCard)
        let data = try JSONEncoder().encode(route)
        let decoded = try JSONDecoder().decode(ClientsRoute.self, from: data)
        #expect(decoded == route)
    }

    @Test("A whole path round-trips through Codable in order")
    func pathRoundTrip() throws {
        let path: [ClientsRoute] = [.profile(id: "client-1"), .profile(id: "client-2")]
        let data = try JSONEncoder().encode(path)
        let decoded = try JSONDecoder().decode([ClientsRoute].self, from: data)
        #expect(decoded == path)
    }
}
