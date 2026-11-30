//
//  ProfileNotesSection.swift
//  FloorMobile
//

import SwiftUI

/// What the associates wrote about the client, on their profile, as the
/// mockup draws it ("Fiche client — Profile", "Notes"): the latest notes in
/// one card — each one's text over the line that says when and where it was
/// written —, then the row that leads to all of them.
///
/// Nothing opens yet: "Add" and "All N notes" do nothing, and a note is
/// plain text until it has somewhere to lead.
struct ProfileNotesSection: View {
    /// A note about the client.
    struct Note: Identifiable {
        let text: String
        /// When, where and by whom it was written, on one line.
        let detail: String

        var id: String { text }
    }

    /// The latest notes, the newest first.
    let notes: [Note]
    /// How many notes the client has in all.
    let total: Int

    var body: some View {
        VStack(spacing: 0) {
            ProfileSectionHeader(title: String(localized: "Notes"), addLabel: String(localized: "Add a note"))

            VStack(alignment: .leading, spacing: 0) {
                ForEach(notes) { note in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(note.text)
                            .font(.subheadline)
                            .foregroundStyle(Color(.OnSurface.textPrimary))
                        Text(note.detail)
                            .appFont(.rowDetail)
                            .foregroundStyle(Color(.OnSurface.textSecondary))
                    }
                    .padding(.vertical, 14)
                    CardDivider(inset: 0)
                }

                Button {} label: {
                    HStack {
                        Text("All \(total) notes")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .accessibilityHidden(true)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(.Base.ink))
                    .frame(minHeight: 48)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // The mockup's margins inside the card.
            .padding(.horizontal, AppSpacing.cardInset)
            .padding(.top, 4)
            .cardStyle()
        }
    }
}

// MARK: - Previews

#Preview("The mockup's") {
    ProfileNotesSection(notes: ClientProfileSample.notes, total: ClientProfileSample.notesTotal)
        .padding(.horizontal, AppSpacing.screenInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ambientBackground()
}
