//
//  ClientNotes.swift
//  FloorMobile
//

import Foundation

/// What the associates wrote about one client, as their profile carries it:
/// the most recently written notes — 10 at most, the newest first —, and
/// how many there are in all. `client/{id}` sends them beside the card, in
/// the same answer (`ClientProfile.Details.notes`); a plain value, never
/// stored.
nonisolated struct ClientNotes: Sendable, Equatable {
    /// The most recently written, the newest first — an edit does not bring
    /// a note back to the top: not all of them (`total`).
    let items: [Note]
    /// How many notes the client has in all, whoever wrote them.
    let total: Int

    /// A note about the client.
    nonisolated struct Note: Identifiable, Sendable, Equatable {
        let id: String
        /// What it says — a voice note's raw transcript until it is cleaned
        /// up —; `nil` while a voice note is not transcribed.
        let text: String?
        /// When it was written: the list's order.
        let createdAt: Date
        /// When it was last changed.
        let updatedAt: Date
        /// The store it was written in; `nil` without one — and from a server
        /// that does not send it yet (02/12).
        let storeName: String?
        /// Who wrote it; `nil` for a note no associate wrote.
        let salesAssociateName: String?
    }
}
