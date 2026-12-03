//
//  ProfileNotesSection.swift
//  FloorMobile
//

import SwiftUI

/// What the associates wrote about the client, on their profile, as the
/// mockup draws it ("Fiche client — Profile", "Notes"): the three latest
/// notes in one card (the user's choice, 02/12: the mockup draws two) — each
/// one's text, three lines at most, over the line that says when, where and
/// by whom it was written —, then the row that leads to all of them, when
/// there are more.
///
/// A voice note not transcribed yet has nothing to read, and is left out.
/// Without a note to display, the section shows nothing (the user's choice,
/// 02/12).
///
/// Nothing opens yet: "Add" and "All N notes" do nothing, and a note is
/// plain text until it has somewhere to lead.
struct ProfileNotesSection: View {
    let notes: ClientNotes

    var body: some View {
        // Nothing without a note to read.
        if !displayedNotes.isEmpty {
            content
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            ProfileSectionHeader(title: String(localized: "Notes"), addLabel: String(localized: "Add a note"))

            VStack(alignment: .leading, spacing: 0) {
                ForEach(displayedNotes) { note in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(note.text ?? "")
                            .font(.subheadline)
                            .foregroundStyle(Color(.OnSurface.textPrimary))
                            .lineLimit(3)
                        Text(([note.createdAt.formatted(.dateTime.day().month(.abbreviated).year())]
                            + [note.storeName, note.salesAssociateName].compactMap(\.self))
                            .joined(separator: " · "))
                            .appFont(.rowDetail)
                            .foregroundStyle(Color(.OnSurface.textSecondary))
                    }
                    .padding(.vertical, 14)
                    if note.id != displayedNotes.last?.id || hasMoreNotes {
                        CardDivider(inset: 0)
                    }
                }

                if hasMoreNotes {
                    SeeAllRow(title: String(localized: "All \(notes.total) notes"))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // The mockup's margins inside the card.
            .padding(.horizontal, AppSpacing.cardInset)
            .padding(.top, 4)
            .cardStyle()
        }
    }

    /// The three latest notes with something to read.
    private var displayedNotes: [ClientNotes.Note] {
        Array(notes.items.filter { $0.text != nil }.prefix(3))
    }

    /// Whether the client has more notes than the card displays.
    private var hasMoreNotes: Bool {
        notes.total > displayedNotes.count
    }
}

// MARK: - Previews

private let previewNotes = ClientNotes(
    items: [
        .init(
            id: "n1",
            text: "Took the Kensington in honey, 48 regular, no alterations. "
                + "Looked at the Harrington in black, size 48, will think about it.",
            createdAt: .now.addingTimeInterval(-3 * 86_400), updatedAt: .now.addingTimeInterval(-3 * 86_400),
            storeName: "Regent Street", salesAssociateName: "Max Lenval"
        ),
        .init(
            id: "n2", text: nil,
            createdAt: .now.addingTimeInterval(-20 * 86_400), updatedAt: .now.addingTimeInterval(-20 * 86_400),
            storeName: nil, salesAssociateName: "Max Lenval"
        ),
        .init(
            id: "n3",
            text: "Asked about the Kensington trench in honey, 48 regular; wanted to wait for spring.",
            createdAt: .now.addingTimeInterval(-90 * 86_400), updatedAt: .now.addingTimeInterval(-90 * 86_400),
            storeName: nil, salesAssociateName: "Max Lenval"
        ),
    ],
    total: 7
)

// Two notes to read — the voice note not transcribed is left out —, then
// "All 7 notes".
#Preview("Notes") {
    ProfileNotesSection(notes: previewNotes)
        .padding(.horizontal, AppSpacing.screenInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ambientBackground()
}
