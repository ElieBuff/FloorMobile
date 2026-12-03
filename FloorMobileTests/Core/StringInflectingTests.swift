//
//  StringInflectingTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

@Suite("String inflecting a phrase")
struct StringInflectingTests {

    /// The phrase in English, whatever the language of the device running
    /// the tests.
    private static func english(_ phrase: LocalizedStringResource) -> String {
        var phrase = phrase
        phrase.locale = Locale(identifier: "en_US")
        return String(inflecting: phrase)
    }

    @Test("The noun agrees with the number, the markup gone", arguments: [
        (1, "1 piece"), (3, "3 pieces"),
    ])
    func nounAgrees(count: Int, expected: String) {
        #expect(Self.english("^[\(count) piece](inflect: true)") == expected)
    }
}
