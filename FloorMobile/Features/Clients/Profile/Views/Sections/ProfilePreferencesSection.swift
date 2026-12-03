//
//  ProfilePreferencesSection.swift
//  FloorMobile
//

import SwiftUI

/// What the client likes, on their profile, as the mockup draws it ("Fiche
/// client — Profile", "Preferences"): their sizes and tastes as associates
/// wrote them, a white tag each, then what Tolby's intelligence worked out
/// (origin `ai`), in its violet, and the line that says so.
///
/// What Tolby worked out comes in as what the intelligence writes, as the
/// filters it understood do ("Your description"): each tag's capsule grows
/// into view (`.intelligenceArrival`) as its word comes out of a violet bar
/// (`.intelligenceReveal`), half a second after the section appears, one
/// 0.22 s after the other; the line under them, once they are in.
///
/// "Add" does nothing yet.
///
/// A gap to the mockup: the line under the tags comes in as a tag's capsule
/// does, growing a little, where the mockup only fades it in — one
/// modifier for both.
struct ProfilePreferencesSection: View {
    /// The client's tags and who wrote each (`ClientProfile.Details.preferenceTags`).
    let tags: [(origin: String, text: String)]

    /// What associates wrote.
    private var stated: [String] {
        tags.filter { $0.origin != "ai" }.map(\.text)
    }

    /// What Tolby's intelligence worked out from what they bought and asked.
    private var workedOut: [String] {
        tags.filter { $0.origin == "ai" }.map(\.text)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ProfileSectionHeader(
                title: String(localized: "Preferences"), addLabel: String(localized: "Add a preference")
            )

            VStack(alignment: .leading, spacing: 8) {
                FlowLayout(spacing: 8, lineSpacing: 8) {
                    ForEach(stated, id: \.self) { preference in
                        Text(verbatim: preference)
                            .tagStyle(.large, background: Color(.Base.paper), foreground: Color(.OnSurface.textPrimary))
                    }
                }
                if !workedOut.isEmpty {
                    FlowLayout(spacing: 8, lineSpacing: 8) {
                        ForEach(Array(workedOut.enumerated()), id: \.element) { index, preference in
                            workedOutTag(preference, delay: 0.5 + 0.22 * Double(index))
                        }
                    }
                    workedOutLine
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// A preference Tolby worked out: its word in Tolby's violet, coming in
    /// `delay` after the section appears.
    private func workedOutTag(_ preference: String, delay: TimeInterval) -> some View {
        Text(verbatim: preference)
            .intelligenceReveal(delay: delay)
            .tagStyle(.large, background: Color(.Base.paper), foreground: Color(.Pebble.deep))
            .intelligenceArrival(delay: delay)
            .accessibilityLabel(String(localized: "\(preference), worked out by Tolby"))
    }

    /// "Worked out by Tolby Intelligence", as Tolby's label
    /// (`IntelligenceLabel`), once the tags above are in (1.8 s, the
    /// mockup's).
    private var workedOutLine: some View {
        IntelligenceLabel {
            Text("Worked out by Tolby Intelligence")
        }
        .padding(.horizontal, 4)
        .padding(.top, 2)
        .intelligenceArrival(delay: 1.8)
        // Said by each tag above.
        .accessibilityHidden(true)
    }
}

// MARK: - Previews

// Sizes and tastes as the dev server writes them, one worked out by Tolby;
// then a client Tolby worked nothing out for.
#Preview("Preferences") {
    VStack(spacing: 0) {
        ProfilePreferencesSection(tags: [
            ("manual", "Shoe 38 EU"), ("manual", "Top M"), ("ai", "Height 168 cm"),
            ("manual", "Camel"), ("manual", "No polyester"), ("ai", "Cashmere"),
        ])
        ProfilePreferencesSection(tags: [("manual", "Shoe 38 EU"), ("manual", "Gold")])
    }
    .padding(.horizontal, AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .ambientBackground()
}
