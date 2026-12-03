//
//  DecimalPriceTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

/// The wording belongs to the locale — the symbol's place, the separators —,
/// so the tests pin what the choice of precision guarantees rather than the
/// strings themselves.
@Suite("Decimal as a price")
struct DecimalPriceTests {

    @Test("A round amount has no decimals")
    func roundAmountHasNoDecimals() {
        let price = Decimal(199).formattedPrice(currency: "EUR")

        #expect(price.contains("199"))
        #expect(!price.contains("00"))
    }

    @Test("An amount with cents keeps two decimals, a tenth written as such", arguments: [
        ("749.95", "95"), ("2145.9", "90"),
    ])
    func centsKeepTwoDecimals(amount: String, cents: String) throws {
        let price = try #require(Decimal(string: amount)).formattedPrice(currency: "EUR")

        #expect(price.contains(cents))
    }

    @Test("The currency is the one given, euros without one")
    func currency() {
        #expect(Decimal(5).formattedPrice(currency: "GBP").contains("£"))
        #expect(Decimal(5).formattedPrice(currency: nil).contains("€"))
    }
}
