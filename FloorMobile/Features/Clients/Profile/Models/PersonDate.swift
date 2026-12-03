//
//  PersonDate.swift
//  FloorMobile
//

import Foundation

/// One date of a person — a birthday, a wedding anniversary, a trip —: a
/// client's own, or a member of their household's, both in this shape in
/// `client/{id}` (the server's `PersonDateItem`). A plain value, never stored.
///
/// The day is kept as the server wrote it, its year, month and day, whatever
/// the precision says of them: a member of the household is written back
/// whole (`PUT client/{id}/household/{memberId}`), and a date sent back other
/// than as it was read is a new date to the server — its id and its origin
/// lost. What the precision makes true (no year for `day`…) is the screen's
/// to read.
///
/// Its kind, precision and origin are kept as the server writes them, in
/// text: a value a later server adds passes as it is. The kinds and
/// precisions an associate can pick come from `GET setup` (`FieldValue`,
/// `date.kind` and `date.precision`).
nonisolated struct PersonDate: Identifiable, Sendable, Equatable {
    /// What removing the date takes.
    let id: String
    /// `birthday`, `anniversary` (the couple's wedding) or `other` today.
    let kind: String
    /// What an `other` date is ("Trip to Japan"); `nil` for the two
    /// anniversaries.
    let label: String?
    /// The year as written; it means something under `full` and `month_year`
    /// only.
    let year: Int
    /// The month, 1 to 12.
    let month: Int
    /// The day as written; it means something under `full` and `day` only.
    let day: Int
    /// What of the date is known: `full` (day, month and year), `day` (day and
    /// month), `month` (the month alone) or `month_year` (the month and the
    /// year) today.
    let precision: String
    /// Whether it comes back every year (the two anniversaries always do).
    let recurring: Bool
    /// Who wrote it: `manual`, an associate by hand, or `ai`, Tolby from the
    /// client's notes and messages.
    let origin: String
}
