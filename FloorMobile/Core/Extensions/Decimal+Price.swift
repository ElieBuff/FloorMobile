//
//  Decimal+Price.swift
//  FloorMobile
//

import Foundation

nonisolated extension Decimal {
    /// A price as the mockups write it: "€199" for a round amount, "€749.95"
    /// otherwise — never "€199.00".
    ///
    /// Apple's currency style does the rest (`.currency(code:)`): the
    /// symbol's place and the separators follow the locale ("199 €" in
    /// French). Only the precision is chosen here: 0…2 would write
    /// "€2,145.9". `currency` is an ISO 4217 code; without one, euros — what
    /// the server converts every total to.
    func formattedPrice(currency: String?) -> String {
        var whole = Decimal()
        var amount = self
        NSDecimalRound(&whole, &amount, 0, .plain)
        return formatted(.currency(code: currency ?? "EUR").precision(.fractionLength(whole == self ? 0 : 2)))
    }
}
