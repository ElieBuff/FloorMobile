//
//  PersonPreference.swift
//  FloorMobile
//

import Foundation

/// One taste of a person: a client's own, or a member of their household's —
/// both arrive in this shape in `client/{id}` (the server's
/// `PersonPreferenceItem`). A plain value, never stored.
///
/// Every value the server writes is kept as it came, in text: a value a later
/// server adds passes as it is, and a screen that must react to one value
/// tests that value, any other taking its default. The values an associate
/// can pick come from `GET setup` (`FieldValue`, `preference.axis` and
/// `preference.polarity`).
nonisolated struct PersonPreference: Identifiable, Sendable, Equatable {
    /// What removing the taste takes.
    let id: String
    /// What the taste is about: `color`, `material`, `metal`, `category`,
    /// `brand`, `scent`, `style` today, or `other` — a taste said in a
    /// sentence (`text`).
    let axis: String
    /// Its value, canonical — English, lowercase, a colour of the palette for
    /// `color` (`preference.color` in `GET setup`); `nil` for `other`.
    let value: String?
    /// `likes` or `dislikes` today.
    let polarity: String
    /// The sentence of an `other` taste, the whole taste; `nil` for any other
    /// axis, which a screen writes from its axis, polarity and value.
    let text: String?
    /// Who wrote it: `manual`, an associate by hand, or `ai`, Tolby from the
    /// client's notes and messages.
    let origin: String
}

nonisolated extension PersonPreference {

    // MARK: - Display

    /// The taste on its tag: the sentence of an `other` one; else its value,
    /// its first letter in capitals — "Camel" —, "No polyester" for one the
    /// person dislikes. `nil` with neither a sentence nor a value: nothing to
    /// write.
    var displayText: String? {
        guard let value else { return text }
        let word = value.prefix(1).uppercased() + value.dropFirst()
        return polarity == "dislikes" ? String(localized: "No \(value)") : word
    }
}
