//
//  PhoneContactTests.swift
//  FloorMobileTests
//

import Testing
@testable import FloorMobile

/// Where a person stands among the phone's contacts that carry their number
/// (`PhoneContact.status`): what "Save to phone" shows.
@Suite("Phone contact")
struct PhoneContactTests {

    private static let diego = PhoneContact(firstName: "Diego", lastName: "Ramos", phone: "+44 7700 900321")

    private static func match(_ id: String, _ first: String, _ last: String) -> PhoneContact.Match {
        PhoneContact.Match(id: id, firstName: first, lastName: last)
    }

    @Test("No contact carries the number: absent")
    func noContactIsAbsent() {
        #expect(Self.diego.status(among: []) == .absent)
    }

    @Test("A contact with the number and the name: saved")
    func sameNameIsSaved() {
        #expect(Self.diego.status(among: [Self.match("1", "Diego", "Ramos")]) == .saved)
    }

    @Test("Case, accents and spaces around a name do not make it another name")
    func nameIsComparedLoosely() {
        #expect(Self.diego.status(among: [Self.match("1", " diégo ", "RAMOS")]) == .saved)
    }

    @Test("The number under another name: outdated, by that contact's id")
    func otherNameIsOutdated() {
        #expect(Self.diego.status(among: [Self.match("7", "Maria", "Ramos")]) == .outdated(id: "7"))
    }

    @Test("A contact with the name wins over another with the same number")
    func sameNameWins() {
        let matches = [Self.match("7", "Maria", "Ramos"), Self.match("1", "Diego", "Ramos")]
        #expect(Self.diego.status(among: matches) == .saved)
    }

    @Test("A person with a last name only matches a contact written the same way")
    func lastNameOnly() {
        let ramos = PhoneContact(firstName: nil, lastName: "Ramos", phone: "+44 7700 900321")
        #expect(ramos.status(among: [Self.match("1", "", "Ramos")]) == .saved)
        #expect(ramos.status(among: [Self.match("1", "Diego", "Ramos")]) == .outdated(id: "1"))
    }
}
