//
//  PersonDateDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of a `PersonDate`: one date, as `client/{id}` lists a client's own
/// (`dates`) and each household member's (the BFF's `clientDateSchema`).
/// Read-only for now: setting and removing a date come with their screen.
nonisolated enum PersonDateDTO {
    struct Response: Decodable, Sendable {
        var id: String
        var kind: String
        var label: String?
        /// `YYYY-MM-DD`, a day with no time nor time zone.
        var date: String
        var precision: String
        var recurring: Bool
        var origin: String
    }
}

nonisolated extension PersonDate {
    /// The date with its day as the server wrote it; `nil` for a day that is
    /// not `YYYY-MM-DD` — which the server, validating it, never sends: no
    /// more than this line for it.
    ///
    /// Read in GMT, as a day written down: the device's time zone would read
    /// the day before west of UTC.
    init?(dto: PersonDateDTO.Response) {
        guard let day = Date(calendarDay: dto.date, in: .gmt) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let components = calendar.dateComponents([.year, .month, .day], from: day)
        guard let year = components.year, let month = components.month, let dayOfMonth = components.day else {
            return nil
        }
        self.init(
            id: dto.id, kind: dto.kind, label: dto.label,
            year: year, month: month, day: dayOfMonth,
            precision: dto.precision, recurring: dto.recurring, origin: dto.origin
        )
    }
}
