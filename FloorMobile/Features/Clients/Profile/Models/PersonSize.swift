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
/// associate can pick come from `GET setup` (`FieldValue`, `size.kind` and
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

nonisolated extension PersonSize {

    // MARK: - Display

    /// The size on its tag: its kind from the catalogue (`size.kind.<kind>`),
    /// the value, then the system in capitals — "Shoe 38 EU" —, centimetres
    /// as written — "Belt 80 cm" —, no system for letters or when none was
    /// said — "Top M", "Glove 7".
    var displayText: String {
        let kind = String(localized: LocalizedStringResource(stringLiteral: "size.kind.\(kind)"))
        let unit: String? = switch system {
        case nil, "alpha": nil
        case "cm": "cm"
        case let system?: system.uppercased()
        }
        return [kind, value, unit].compactMap { $0 }.joined(separator: " ")
    }
}
