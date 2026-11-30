//
//  ClientSummaryDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of `ClientSummary`: what `client/{id}/summary` serves — the
/// five fields of one client's AI summary, always in English. Read-only.
nonisolated enum ClientSummaryDTO {
    struct Response: Decodable, Sendable {
        var title: String
        var brief: String
        var prose: String
        var nextStep: String
        /// `POSITIVE`, `NEUTRAL` or `NEGATIVE`.
        var mood: String
    }
}

nonisolated extension ClientSummary {
    /// Maps the DTO into the summary; a mood this build does not
    /// know becomes `nil`.
    init(dto: ClientSummaryDTO.Response) {
        self.init(
            title: dto.title,
            brief: dto.brief,
            prose: dto.prose,
            nextStep: dto.nextStep,
            mood: Mood(rawValue: dto.mood)
        )
    }
}
