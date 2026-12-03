//
//  ClientProfileDetailsDTOTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

/// `client/{id}` as the dev BFF served it on 02/12 for a seeded client
/// (`client_details.json`): the card, then the client's tastes, sizes, dates,
/// household, wishlist, waitlist, latest transactions and latest notes.
@Suite("Client profile details DTO")
struct ClientProfileDetailsDTOTests {

    /// The captured answer, decoded the way `APIClient` decodes it.
    private static func dto() throws -> ClientProfileDetailsDTO.Response {
        try APIClient.makeDecoder().decode(ClientProfileDetailsDTO.Response.self, from: try Fixture.data("client_details"))
    }

    /// A date's day as written: year, month, day.
    private static func day(of date: PersonDate) -> [Int] {
        [date.year, date.month, date.day]
    }

    // MARK: - Card

    @Test("The card comes first, with the client's number and statuses")
    func cardMaps() throws {
        let client = ClientProfile.Details(dto: try Self.dto()).client

        #expect(client.id == "b0b42b5d-655b-44c8-b339-0493cfcb6f4c")
        #expect(client.externalId == "seed-client-008412")
        #expect(client.statuses == ["recent", "awaitingReply"])
        #expect(client.displayName == "Jeanne full")
        #expect(client.storeName == "Floor Paris")
        #expect(client.salesAssociateName == "Elie Buff")
    }

    // MARK: - Tastes and sizes

    @Test("Every taste is kept in the server's order, those typed by hand first")
    func preferencesMap() throws {
        let preferences = ClientProfile.Details(dto: try Self.dto()).preferences

        #expect(preferences.count == 16)
        #expect(preferences.map(\.origin) == Array(repeating: "manual", count: 13) + ["ai", "ai", "ai"])
        let sentence = try #require(preferences.first)
        #expect(sentence.axis == "other")
        #expect(sentence.value == nil)
        #expect(sentence.text == "Loves jazz and Tuesday morning appointments")
        #expect(preferences[2] == PersonPreference(
            id: "01M8KNM16FVJEEAZCH03YWGAY4", axis: "material", value: "polyester", polarity: "dislikes", text: nil,
            origin: "manual"
        ))
    }

    @Test("Every size is kept, one written in no system with none")
    func sizesMap() throws {
        let sizes = ClientProfile.Details(dto: try Self.dto()).sizes

        #expect(sizes.count == 12)
        let glove = try #require(sizes.first { $0.kind == "glove" })
        #expect(glove.system == nil)
        #expect(glove.value == "7")
        #expect(sizes.last?.origin == "ai")
    }

    // MARK: - Dates

    @Test("A date keeps its day as written, whatever its precision")
    func datesMap() throws {
        let dates = ClientProfile.Details(dto: try Self.dto()).dates

        #expect(dates.count == 5)
        let birthday = try #require(dates.first)
        #expect(birthday.kind == "birthday")
        #expect(Self.day(of: birthday) == [1985, 3, 14])
        #expect(birthday.precision == "full")
        #expect(birthday.recurring)
        // An anniversary to the day: its year is no part of it, and kept all the same.
        let anniversary = try #require(dates.first { $0.kind == "anniversary" })
        #expect(Self.day(of: anniversary) == [2012, 6, 21])
        #expect(anniversary.precision == "day")
        let trip = try #require(dates.first { $0.label == "Trip to Japan" })
        #expect(trip.precision == "month_year")
        #expect(!trip.recurring)
    }

    @Test("A day is kept as written: year, month, day — the first of a year stays in it")
    func dayIsKeptAsWritten() throws {
        var dto = try Self.dto()
        dto.dates[0].date = "2000-01-01"

        let birthday = try #require(ClientProfile.Details(dto: dto).dates.first)

        #expect(Self.day(of: birthday) == [2000, 1, 1])
    }

    @Test("A day the server would not write leaves its date out, the others kept")
    func malformedDateIsLeftOut() throws {
        var dto = try Self.dto()
        dto.dates[1].date = "21/06/2012"

        let dates = ClientProfile.Details(dto: dto).dates

        #expect(dates.count == 4)
        #expect(!dates.contains { $0.kind == "anniversary" })
    }

    // MARK: - Household

    @Test("Each member comes with their own card when they are a client, and their rows")
    func householdMaps() throws {
        let household = ClientProfile.Details(dto: try Self.dto()).household

        #expect(household.map(\.relation) == ["husband", "daughter", "son", "mother", "sister", "friend"])
        let husband = try #require(household.first)
        #expect(husband.linkedClient?.displayName == "Jeffrey Fuller")
        #expect(husband.linkedClient?.storeName == "Floor New York")
        #expect(husband.version == 12)
        #expect(husband.dates.count == 2)
        #expect(husband.sizes.count == 4)
        #expect(husband.preferences.count == 3)
        let sister = try #require(household.first { $0.relation == "sister" })
        #expect(sister.firstName == nil)
        #expect(sister.linkedClient == nil)
        #expect(sister.origin == "ai")
        #expect(sister.sizes.isEmpty)
    }

    // MARK: - Lists

    @Test("Both lists keep the server's order, each line its product, variant, traits, image and dates")
    func listsMap() throws {
        let details = ClientProfile.Details(dto: try Self.dto())

        #expect(details.wishlist.items.count == 5)
        #expect(details.waitlist.items.count == 5)
        let wish = try #require(details.wishlist.items.first)
        #expect(wish.productName == "CIRÉ BELLE")
        #expect(wish.productId == "9484203557112")
        #expect(wish.variantId == "9484203557112::color::cherry-red")
        #expect(wish.spec == [ProductSpec(key: "color", value: "cherry-red")])
        #expect(wish.imageURL?.host() == "cdn.shopify.com")
        #expect(wish.origin == "manual")
        #expect(wish.availability == "waiting")
        #expect(wish.inStockSince == nil)
        #expect(wish.addedAt == Date(timeIntervalSince1970: 1_795_536_300))  // 2026-11-24T16:05:00Z
        // Any of the product will do: no variant, no trait.
        #expect(details.wishlist.items[2].variantId == nil)
        #expect(details.wishlist.items[2].spec.isEmpty)
        // A variant of two traits, in the server's order; no image for it.
        let robe = try #require(details.wishlist.items.last)
        #expect(robe.spec == [ProductSpec(key: "color", value: "green"), ProductSpec(key: "size", value: "S")])
        #expect(robe.imageURL == nil)
        #expect(details.waitlist.items.first?.productName == "Pull PEACE")
        #expect(details.waitlist.items.last?.spec.map(\.value) == ["navy", "M"])
    }

    // MARK: - Transactions

    @Test("The latest transactions, the latest first, each with its lines, store and associate; the client's totals")
    func transactionsMap() throws {
        let transactions = ClientProfile.Details(dto: try Self.dto()).transactions

        #expect(transactions.items.count == 10)
        #expect(transactions.total == 10)
        #expect(transactions.totalUnits == 14)
        #expect(transactions.totalSpent == Decimal(string: "2145.9"))
        let latest = try #require(transactions.items.first)
        #expect(latest.id == "01M8TQT0R4KFRAHN00GPTAF7KV")
        #expect(latest.date == Date(timeIntervalSince1970: 1_795_280_700))  // 2026-11-21T17:05:00Z
        #expect(latest.status == "PAID")
        #expect(latest.amount == 199)
        #expect(latest.currency == "EUR")
        #expect(latest.storeName == "Floor Paris")
        #expect(latest.salesAssociateName == "Elie Buff")
        let doudoune = try #require(latest.items.first)
        #expect(latest.items.count == 1)
        #expect(doudoune.quantity == 1)
        #expect(doudoune.price == 199)
        #expect(doudoune.currency == "EUR")
        #expect(doudoune.productId == "9484203786488")
        #expect(doudoune.variantId == "48273262510328")
        #expect(doudoune.productName == "DOUDOUNE AVYNA")
        #expect(doudoune.imageURL?.host() == "cdn.shopify.com")
        #expect(doudoune.spec == [ProductSpec(key: "color", value: "navy"), ProductSpec(key: "size", value: "M")])
        // Two lines, the second of two pieces: its price is for both.
        let carmen = try #require(transactions.items.first { $0.items.first?.productName == "ROBE CARMEN" })
        #expect(carmen.amount == 193)
        #expect(carmen.items.map(\.quantity) == [1, 2])
        #expect(carmen.items.last?.price == 98)
        // A product with no image.
        let quiberon = try #require(transactions.items.first { $0.items.first?.productName == "VESTE QUIBERON" })
        #expect(quiberon.items.first?.imageURL == nil)
    }

    // MARK: - Notes

    @Test("The latest notes, the newest first, each with its text, its dates and its author; how many in all")
    func notesMap() throws {
        let notes = ClientProfile.Details(dto: try Self.dto()).notes

        #expect(notes.items.count == 10)
        #expect(notes.total == 15)
        let latest = try #require(notes.items.first)
        #expect(latest.id == "01M8TQVVXBP4K6RMB9XJSD5JGG")
        #expect(latest.text?.hasPrefix("Doudoune Avyna navy en M") == true)
        #expect(latest.createdAt == Date(timeIntervalSince1970: 1_795_282_200))  // 2026-11-21T17:30:00Z
        #expect(latest.updatedAt == latest.createdAt)
        // Not sent yet (02/12).
        #expect(latest.storeName == nil)
        #expect(latest.salesAssociateName == "Elie Buff")
        #expect(notes.items.last?.id == "01M8TQV9EEXRCZ41SBZMDQB9ZW")
    }

    // MARK: - A value a later server adds

    @Test("A value this build has never seen passes as it is: no line is left out for it")
    func newValuesPass() throws {
        var dto = try Self.dto()
        dto.preferences[0].polarity = "neutral"
        dto.dates[0].precision = "week"
        dto.wishlist[0].availability = "reserved"
        dto.household[0].relation = "godmother"

        let details = ClientProfile.Details(dto: dto)

        #expect(details.preferences.count == 16)
        #expect(details.preferences.first?.polarity == "neutral")
        #expect(details.dates.count == 5)
        #expect(details.dates.first?.precision == "week")
        #expect(details.wishlist.items.count == 5)
        #expect(details.wishlist.items.first?.availability == "reserved")
        #expect(details.household.first?.relation == "godmother")
    }
}
