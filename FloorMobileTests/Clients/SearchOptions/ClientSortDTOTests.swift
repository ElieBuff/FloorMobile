//
//  ClientSortDTOTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

@Suite("Client sort DTO")
struct ClientSortDTOTests {

    private static func sorts() throws -> [ClientSortDTO.Response] {
        try APIClient.makeDecoder().decode(SetupDTO.Response.self, from: try Fixture.data("setup")).clientConfiguration.sorts
    }

    @Test("The setup's sorts decode in their positions, the name by default")
    func setupDecodes() throws {
        let sorts = try Self.sorts()

        #expect(sorts.map(\.value) == [
            "name", "lastPurchase", "spent12M", "spentLifetime", "createdDate", "segment", "contactedByMe",
        ])
        #expect(sorts.map(\.position) == Array(0..<7))
        #expect(sorts.filter(\.isDefault).map(\.value) == ["name"])
    }

    @Test("A sort maps with its direction and its position as rank")
    func sortMaps() throws {
        let dto = try #require(try Self.sorts().first { $0.value == "lastPurchase" })

        let sort = ClientSort(dto: dto)

        #expect(sort.labelKey == "client.sort.lastPurchase")
        #expect(sort.directionRaw == "desc")
        #expect(sort.direction == .desc)
        #expect(sort.isDefault == false)
        #expect(sort.rank == 1)
    }
}
