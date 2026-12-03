//
//  ClientNotesDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of `ClientNotes`: the `notes` of `client/{id}`, in the shared
/// `clientNotesSchema` (`@floor/types`) — "View all" (`client/{id}/notes`)
/// will answer in the same shape. Read-only: writing a note comes with its
/// screen.
nonisolated enum ClientNotesDTO {
    struct Response: Decodable, Sendable {
        var items: [Note]
        var total: Int
    }

    /// One note, as the server's `clientNoteCardSchema` writes it.
    struct Note: Decodable, Sendable {
        var id: String
        var text: String?
        var createdAt: Date
        var updatedAt: Date
        /// Absent from a server that does not send it yet (02/12).
        var store: StoreSnapshotDTO?
        var salesAssociate: SalesAssociateSnapshotDTO?
    }
}

nonisolated extension ClientNotes {
    /// The notes in the server's order, the newest first, and their count.
    init(dto: ClientNotesDTO.Response) {
        self.init(items: dto.items.map(Note.init(dto:)), total: dto.total)
    }
}

nonisolated extension ClientNotes.Note {
    /// Its store and its author flattened into display names.
    init(dto: ClientNotesDTO.Note) {
        self.init(
            id: dto.id,
            text: dto.text,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt,
            storeName: dto.store?.name,
            salesAssociateName: dto.salesAssociate.flatMap {
                PersonName.display(first: $0.firstName, last: $0.lastName)
            }
        )
    }
}
