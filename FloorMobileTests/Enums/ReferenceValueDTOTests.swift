//
//  ReferenceValueDTOTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

@Suite("Reference value DTO")
struct ReferenceValueDTOTests {

    private static func segments() throws -> [ReferenceValueDTO.Response] {
        try APIClient.makeDecoder()
            .decode(SetupDTO.Response.self, from: try Fixture.data("setup"))
            .clientConfiguration.segments
    }

    @Test("The setup's segments decode in the brand's order, with their colours")
    func setupDecodes() throws {
        let segments = try Self.segments()

        #expect(segments.map(\.code) == ["VIP", "VIC", "Connoisseur", "One Timer"])
        #expect(segments.last?.style.backgroundColor == "#1454601A")
        #expect(segments.last?.style.textColor == "#1D5560")
    }

    @Test("A value the console has not coloured comes as an empty style")
    func emptyStyle() throws {
        let json = Data(#"{ "code": "Explorer", "style": {} }"#.utf8)

        let dto = try APIClient.makeDecoder().decode(ReferenceValueDTO.Response.self, from: json)

        #expect(dto.code == "Explorer")
        #expect(dto.style.backgroundColor == nil)
        #expect(dto.style.textColor == nil)
    }

    @Test("A value maps under its key, with its colours, raw, and the rank it is given")
    func valueMaps() throws {
        let dto = try #require(try Self.segments().first { $0.code == "Connoisseur" })

        let value = FieldValue(dto: dto, key: .clientSegment, rank: 1)

        #expect(value.id == "client.segment|Connoisseur")
        #expect(value.entityName == "client")
        #expect(value.field == "segment")
        #expect(value.value == "Connoisseur")
        #expect(value.backgroundColorHex == "#1454600D")
        #expect(value.textColorHex == "#2A5A63")
        #expect(value.rank == 1)
    }
}
