//
//  ProfileSummarySection.swift
//  FloorMobile
//

import SwiftUI

/// What Tolby's intelligence says of the client, first on their profile, as
/// the mockup draws it ("Fiche client — Profile", "AI summary"): Tolby's
/// pebble and the card's name, a few lines on the client, then the next
/// steps it offers, one a row.
///
/// The lines come in as what the intelligence writes
/// (`.intelligenceReveal(.paragraph)`): violet bars where they will be, then
/// the text out of a blur, left in the ink. The rows are there from the
/// start, as the mockup has them (the user's decision, 22/11): they are
/// buttons, and three violet arrivals in one card would be too many.
///
/// A row leads nowhere yet: what each step opens — a message, a stock —
/// has its own plan.
///
/// Each piece is the app's own, taken as it is, where the mockup is a few
/// points away (the user's rule, 22/11): the card is the featured one
/// (`.featuredCardStyle`, without its sweep of light), with no blur behind
/// it — iOS's glass is for controls —; its name is Tolby's label
/// (`IntelligenceLabel`), without the gradient that slides over the
/// mockup's; its rows are cards, their symbol on the app's icon tile
/// (`IconTile`), their detail line a row's (`AppFont.rowDetail`).
struct ProfileSummarySection: View {
    /// A next step the summary offers, under its lines.
    struct Action: Identifiable {
        /// The SF Symbol on its tile.
        let symbol: String
        let title: String
        /// Under the title: where, or why.
        let detail: String

        var id: String { title }
    }

    /// The lines on the client, as the intelligence wrote them.
    let summary: String
    let actions: [Action]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                IntelligenceLabel {
                    Text("AI summary")
                        .accessibilityAddTraits(.isHeader)
                }
                Text(summary)
                    .font(.callout)
                    .intelligenceReveal(.paragraph)
            }
            // The name and the lines start 4 pt in from the rows.
            .padding(.horizontal, 4)

            if !actions.isEmpty {
                VStack(spacing: 6) {
                    ForEach(actions) { action in
                        row(action)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // The mockup's margins inside the card, and under the tabs.
        .padding(EdgeInsets(top: 16, leading: 14, bottom: 14, trailing: 14))
        .featuredCardStyle(sweep: false)
        .padding(.top, 22)
    }

    /// A next step: its symbol on a white tile, its title over its detail, a
    /// chevron. A button, for what it will open; it does nothing yet.
    private func row(_ action: Action) -> some View {
        Button {} label: {
            HStack(spacing: 12) {
                IconTile(
                    icon: Image(systemName: action.symbol), tint: Color(.Base.ink), fill: Color(.Base.paper)
                )
                VStack(alignment: .leading, spacing: 2) {
                    Text(action.title)
                        .font(.subheadline.weight(.semibold))
                    Text(action.detail)
                        .appFont(.rowDetail)
                        .foregroundStyle(Color(.OnSurface.textSecondary))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Color(.Base.ink))
            .multilineTextAlignment(.leading)
            .padding(EdgeInsets(top: 10, leading: 10, bottom: 10, trailing: 12))
            .cardStyle(radius: AppRadius.medium)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews

#Preview("The mockup's") {
    ProfileSummarySection(
        summary: "Bought the Kensington trench on 2 June, 48 regular. Asked last night whether the Harrington comes in black, size 48.",
        actions: [
            .init(symbol: "bag", title: "1 black Harrington in 48 in stock", detail: "Regent Street · Tell Diego"),
            .init(symbol: "bubble.left", title: "Answer Diego", detail: "Next step · he asked last night"),
        ]
    )
    .padding(.horizontal, AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .ambientBackground()
}
