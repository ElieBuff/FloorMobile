//
//  ClientTextFilters.swift
//  FloorMobile
//

import Foundation

/// What a sentence the associate typed or dictated becomes on the server
/// (`client/text-filters`, `ClientService.textFilters(from:using:)`): one
/// filter per condition it describes, then the parts of it no filter covers.
/// A sentence nothing covers is an answer too: no filter, the sentence in
/// `notUnderstood`. An answer to show, not stored — like `ClientItem`.
nonisolated struct ClientTextFilters: Hashable, Sendable {
    /// One per filter the sentence describes, in the server's order.
    var filters: [ClientTextFilter]
    /// The parts of the sentence no filter covers, to show as not understood
    /// whenever there are any.
    var notUnderstood: [String]
}

/// One filter a sentence describes, as the screen shows it — a pill —: its
/// words and its condition together, so removing it removes its condition.
/// The sentence's counterpart of a catalog value (`ClientFilterValue`); once
/// applied, it goes to the search as `ClientFilterChoice.filter`.
nonisolated struct ClientTextFilter: Identifiable, Hashable, Sendable {
    /// The app's own, given at decoding: the server gives none, and a filter
    /// must be found again to be removed.
    let id = UUID()
    /// Shown as is: already in the associate's language, never a key.
    var label: String
    /// The server's condition, never interpreted here: compared whole, to
    /// tell a filter already applied (`ClientFilterDraft.apply`), and sent
    /// back whole to the search (`{ "filter": … }`), which checks it again.
    var condition: JSONValue
}
