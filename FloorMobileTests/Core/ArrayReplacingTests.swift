//
//  ArrayReplacingTests.swift
//  FloorMobileTests
//

import Foundation
import Testing
@testable import FloorMobile

/// What shows an edit where its value already stands: the client the server
/// answered a save with takes its row's place, in a list's pages as in the
/// recent clients, rather than being asked for again.
@Suite("Replacing an element by its id")
struct ArrayReplacingTests {

    /// A made-up value: an id to find it by, a label to tell it was replaced.
    nonisolated private struct Entry: Identifiable, Equatable {
        let id: Int
        var label: String
    }

    private static let entries = [
        Entry(id: 1, label: "Alice"),
        Entry(id: 2, label: "Martin"),
        Entry(id: 3, label: "Diego")
    ]

    @Test("An element takes the place of the one with its id, the others and their order kept")
    func elementIsReplacedInPlace() {
        var entries = Self.entries

        entries.replace(Entry(id: 2, label: "Martine"))

        #expect(entries == [
            Entry(id: 1, label: "Alice"),
            Entry(id: 2, label: "Martine"),
            Entry(id: 3, label: "Diego")
        ])
    }

    @Test("An element the list does not hold changes nothing — it is not appended")
    func unknownElementChangesNothing() {
        var entries = Self.entries
        var none = [Entry]()

        entries.replace(Entry(id: 9, label: "Martine"))
        none.replace(Entry(id: 9, label: "Martine"))

        #expect(entries == Self.entries)
        #expect(none.isEmpty)
    }
}
