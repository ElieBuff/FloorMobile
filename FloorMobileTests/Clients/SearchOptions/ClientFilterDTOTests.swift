//
//  ClientFilterDTOTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

@Suite("Client filter DTO")
struct ClientFilterDTOTests {

    private static func setup() throws -> SetupDTO.Response {
        try APIClient.makeDecoder().decode(SetupDTO.Response.self, from: try Fixture.data("setup"))
    }

    @Test("The setup's filters decode with their values, in the server's order")
    func setupDecodes() throws {
        let filters = try Self.setup().clientConfiguration.filters

        #expect(filters.map(\.id) == [
            "01M86KPNQV6922KVRJT6N9213Z", "01M7MT3J54JNQTQ2Y8GWMHHBQC",
            "01M7MT3J76YM32JA612734Y3BG", "01M7MT3J6Z906FGNA7E3GQEQSG",
        ])
        #expect(filters.map(\.selection) == ["MULTIPLE", "MULTIPLE", "SINGLE", "SINGLE"])
        #expect(filters.map(\.values.count) == [3, 4, 4, 4])
    }

    @Test("A filter maps with its rank, and a value with its date parameter")
    func filterMaps() throws {
        let dto = try #require(try Self.setup().clientConfiguration.filters.last)

        let filter = ClientFilter(dto: dto, rank: 1)

        #expect(filter.id == "01M7MT3J6Z906FGNA7E3GQEQSG")
        #expect(filter.titleKey == "client.filter.lastPurchase")
        #expect(filter.rank == 1)
        let since = try #require(filter.values.last)
        #expect(since.labelKey == "client.filter.value.since")
        #expect(since.label == nil)
        #expect(since.parameters == [ClientFilterValue.Parameter(name: "since", typeRaw: "date")])
    }

    @Test("A value generated from a list carries its label as is, with no key")
    func labelledValueMaps() throws {
        let json = Data(#"{"ref": "r1", "parameters": [], "label": "Gold"}"#.utf8)

        let value = ClientFilterValue(dto: try JSONDecoder().decode(ClientFilterDTO.Value.self, from: json))

        #expect(value == ClientFilterValue(ref: "r1", labelKey: nil, label: "Gold", parameters: []))
    }

    @Test("A filter generated from a list carries the field its values come from")
    func generatedFilterMapsItsValueField() throws {
        let dto = try #require(try Self.setup().clientConfiguration.filters.first { $0.titleKey == "client.filter.tier" })

        let filter = ClientFilter(dto: dto, rank: 1)

        #expect(filter.valueFieldRaw == "client.segment")
        #expect(filter.valueField == .segment)
        #expect(filter.values.map(\.label) == ["VIP", "VIC", "Connoisseur", "One Timer"])
    }

    @Test("Only the filter generated from a list has a value field: one written by hand has none")
    func handWrittenFilterHasNoValueField() throws {
        let filters = try Self.setup().clientConfiguration.filters

        #expect(filters.map { ClientFilter(dto: $0, rank: 0).valueFieldRaw } == [nil, "client.segment", nil, nil])
    }
}
