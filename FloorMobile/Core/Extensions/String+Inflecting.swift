//
//  String+Inflecting.swift
//  FloorMobile
//

import Foundation

nonisolated extension String {
    /// A localized phrase whose words agree with a number, by iOS's automatic
    /// grammar agreement — `"^[\(count) piece](inflect: true)"` reads "1
    /// piece", "3 pieces" —, as plain text, to be joined with other parts.
    ///
    /// The phrase stays a literal where it is written, so the catalogue still
    /// collects it; no table of plurals of ours.
    init(inflecting phrase: LocalizedStringResource) {
        self.init(AttributedString(localized: phrase).characters)
    }
}
