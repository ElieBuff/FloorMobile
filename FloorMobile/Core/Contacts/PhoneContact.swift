//
//  PhoneContact.swift
//  FloorMobile
//

import Foundation

/// What the app writes of a person into the phone's contacts: their first
/// name, their last name and one phone number ("Save to phone", on a
/// client's profile).
///
/// A value of the app's, with its rule, and nothing of iOS's Contacts: what
/// reads and writes the phone is `PhoneContactService`. Nothing of a feature
/// either — a client gives theirs (`ClientItem.phoneContact`).
nonisolated struct PhoneContact: Sendable, Hashable {
    let firstName: String?
    let lastName: String?
    /// The number as the server wrote it; iOS compares it to the phone's
    /// own, with or without a country code.
    let phone: String

    /// A contact of the phone that carries this person's number.
    struct Match: Sendable, Hashable {
        /// The phone's own identifier for the contact.
        let id: String
        let firstName: String
        let lastName: String
    }

    /// Where this person stands among the phone's contacts that carry their
    /// number: saved when one bears their name — case and accents aside —,
    /// outdated when the number is there under another name, absent with no
    /// contact at all.
    ///
    /// By the number alone, never by the name: a namesake in the associate's
    /// phone is never touched. So a client whose number changed is not found
    /// by their name, and saving them makes a second contact.
    func status(among matches: [Match]) -> PhoneContactStatus {
        if matches.contains(where: hasName(of:)) { return .saved }
        guard let other = matches.first else { return .absent }
        return .outdated(id: other.id)
    }

    /// Whether a contact bears this person's name, as the app writes a name
    /// (`PersonName`).
    private func hasName(of match: Match) -> Bool {
        let own = PersonName.display(first: firstName, last: lastName) ?? ""
        let theirs = PersonName.display(first: match.firstName, last: match.lastName) ?? ""
        return own.compare(theirs, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
    }
}

/// Where a person stands in the phone's contacts (`PhoneContact.status`):
/// what "Save to phone" shows.
nonisolated enum PhoneContactStatus: Sendable, Hashable {
    /// No contact carries their number.
    case absent
    /// A contact carries their number and their name.
    case saved
    /// A contact carries their number under another name: `id` is the one
    /// an update rewrites.
    case outdated(id: String)
}
