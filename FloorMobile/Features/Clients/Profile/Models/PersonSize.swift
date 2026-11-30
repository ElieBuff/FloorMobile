//
//  PersonSize.swift
//  FloorMobile
//

import Foundation

/// One size of a person: a client's own, or a member of their household's —
/// both arrive in this shape in `client/{id}` (the server's `PersonSizeItem`),
/// one per kind. A plain value, never stored.
///
/// Its kind, system and origin are kept as the server writes them, in text:
/// a value a later server adds passes as it is. The kinds and systems an
/// associate can pick come from `GET setup` (`EnumValue`, `size.kind` and
/// `size.system`).
nonisolated struct PersonSize: Identifiable, Sendable, Equatable {
    /// What removing the size takes.
    let id: String
    /// What it measures: `shoe`, `clothing`, `top`, `bottom`, `dress`,
    /// `outerwear`, `ring`, `bracelet`, `belt`, `glove`, `hat`, `height`
    /// today.
    let kind: String
    /// The system it is written in — `eu`, `uk`, `us`, `it`, `fr`, `jp`,
    /// `alpha`, `cm` today —; `nil` when not said.
    let system: String?
    /// The size as said, in its system: "39", "10", "M", "172".
    let value: String
    /// Who wrote it: `manual`, an associate by hand, or `ai`, Tolby from the
    /// client's notes and messages.
    let origin: String
}
