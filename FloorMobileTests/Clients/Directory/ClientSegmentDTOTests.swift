//
//  ClientSegmentDTOTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

@Suite("Client segment DTO")
struct ClientSegmentDTOTests {

    private static func segments() throws -> [ClientSegmentDTO.Response] {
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

    @Test("A segment the console has not coloured comes as an empty style")
    func emptyStyle() throws {
        let json = Data(#"{ "code": "Explorer", "style": {} }"#.utf8)

        let dto = try APIClient.makeDecoder().decode(ClientSegmentDTO.Response.self, from: json)

        #expect(dto.code == "Explorer")
        #expect(dto.style.backgroundColor == nil)
        #expect(dto.style.textColor == nil)
    }

    @Test("A segment maps with its colours, raw, and the rank it is given")
    func segmentMaps() throws {
        let dto = try #require(try Self.segments().first { $0.code == "Connoisseur" })

        let segment = ClientSegment(dto: dto, rank: 1)

        #expect(segment.code == "Connoisseur")
        #expect(segment.backgroundColorHex == "#1454600D")
        #expect(segment.textColorHex == "#2A5A63")
        #expect(segment.rank == 1)
    }
}
