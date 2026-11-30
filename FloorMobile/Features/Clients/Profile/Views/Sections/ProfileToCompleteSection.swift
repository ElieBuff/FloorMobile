//
//  ProfileToCompleteSection.swift
//  FloorMobile
//

import SwiftUI

/// What the client's profile has not completed yet, as the mockup draws it
/// ("Fiche client — Profile", "To complete"): the section's name and how many
/// are missing, then a dashed capsule for each — "+ Waitlist", "+ Wishlist" —
/// which a touch hands to the page (`onComplete`): the kind tells the page
/// which quick entry to open, each with its own plan. What is missing is the
/// profile's to say (`ClientProfile.notCompleted`); the section draws nothing
/// when nothing is, as the mockup's complete client has it ("A-Complet").
///
/// A capsule is drawn as "+ Add" is (`ProfileSectionAddButton`): a plus and a
/// word in a tag, in a 44 pt band for the touch — here the large tag, dashed
/// like a channel not agreed to, of the same "not there yet" kind
/// (`AppBorder.dashed`). Side by side, going to a new line when the row runs
/// out (`FlowLayout`), like the channels of "Details": one a line at the
/// largest text sizes.
///
/// Gaps to the mockup, each the app's own piece taken as it is: a capsule at
/// its own width, where the mockup stretches them to fill its row
/// (`FlowLayout` as it is, the user's choice, 26/11); 34 pt high where it
/// draws 44, its word 13 pt Medium where it writes 12.5 semibold
/// (`.tagStyle(.large)`); 5 pt between the plus and the word, as "+ Add",
/// where it has 3; the dashes in the ink at 45 %, the channels', where it has
/// 32 %; the fill white at 60 % (`surfaceMuted`), where it has 45 %; two
/// capsules where it has four — birthday and household wait for the server
/// (the user's decision, 25/11).
struct ProfileToCompleteSection: View {
    /// What the profile has not completed, in the order it offers them.
    let items: [ClientProfile.ToComplete]
    /// A touch on a capsule, with what it offers to complete.
    let onComplete: (ClientProfile.ToComplete) -> Void

    var body: some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ProfileSectionHeader(title: String(localized: "To complete")) {
                    Text("\(items.count) missing")
                        .appFont(.rowDetail)
                        .foregroundStyle(Color(.OnSurface.textSecondary))
                }
                // 6 pt between two capsules, the mockup's, and as much between
                // two lines: the capsules go to a new line only at the largest
                // text sizes, where each is taller than its 44 pt band.
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(items, id: \.self) { item in
                        capsule(item)
                    }
                }
            }
        }
    }

    /// One thing to complete: a plus and its word in a dashed capsule, in
    /// the 44 pt band of a touch.
    private func capsule(_ item: ClientProfile.ToComplete) -> some View {
        Button { onComplete(item) } label: {
            HStack(spacing: 5) {
                Image(systemName: "plus")
                Text(item.label)
            }
            .tagStyle(
                .large,
                background: Color(.OnCanvas.surfaceMuted),
                foreground: Color(.Base.ink),
                border: .dashed()
            )
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.accessibilityLabel)
    }
}

// MARK: - Previews

// The mockup's client, then one whose wishlist has a line.
#Preview("Two to complete, then one") {
    VStack(spacing: 0) {
        ProfileToCompleteSection(items: [.waitlist, .wishlist]) { _ in }
        ProfileToCompleteSection(items: [.waitlist]) { _ in }
    }
    .padding(.horizontal, AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .ambientBackground()
}
