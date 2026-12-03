//
//  HouseholdMember.swift
//  FloorMobile
//

import Foundation

/// One member of a client's household — a partner, a child, a parent, a
/// friend —, with what is known of them: their dates, sizes and tastes, in the
/// shapes of the client's own. From `client/{id}`; a plain value, never
/// stored.
///
/// A member is written back whole (`PUT client/{id}/household/{memberId}`,
/// with `version`): each of their rows goes back exactly as it was read, and
/// a row not sent back is erased. A date the app could not read
/// (`PersonDate.init?(dto:)`, a day the server would not write) is not here:
/// the plan that writes a member must keep it.
nonisolated struct HouseholdMember: Identifiable, Sendable, Equatable {
    /// What replacing or removing the member takes.
    let id: String
    /// Who they are to the client — `wife`, `husband`, `partner`, `daughter`,
    /// `son`, `mother`, `father`, `sister`, `brother`, `friend`, `other`
    /// today —, kept as the server writes it; the values an associate can
    /// pick come from `GET setup` (`FieldValue`, `household.relation`).
    let relation: String
    /// `nil` for a member named by their relation alone ("her daughter").
    let firstName: String?
    /// Their own card when they are a client of the brand too.
    let linkedClient: ClientItem?
    /// Who wrote them: `manual`, an associate by hand, or `ai`, Tolby.
    let origin: String
    /// What their write sends back: it moves on every change of theirs,
    /// whoever writes.
    let version: Int
    /// Their birthday first, then their other dates by date.
    let dates: [PersonDate]
    /// One per kind, in the server's order of kinds.
    let sizes: [PersonSize]
    /// What the associates typed first, then what Tolby found.
    let preferences: [PersonPreference]
}
