//
//  ProfileSummarySection.swift
//  FloorMobile
//

import SwiftUI

/// What Tolby's intelligence says of the client, first on their profile, as
/// the mockup draws it ("Fiche client — Profile", "AI summary"): Tolby's
/// pebble and the card's name, the brief of their summary
/// (`ClientProfile.summary`), then the next step it offers.
///
/// The summary is written by the server's AI, and takes longer than the rest
/// of the profile — up to 40 s. While it is on its way, Tolby says it is at
/// work, as it does reading a sentence ("Your description"): "Tolby is
/// writing…" and its dots (`IntelligenceWorkingText`), over three pale
/// violet bars where the lines will be, crossed in a loop by the reflection
/// (`IntelligenceReveal.loopingReflection`). The brief then comes in as
/// what the intelligence writes (`.intelligenceReveal(.paragraph)`): violet
/// bars, then the text out of a blur, left in the ink. A summary that failed
/// hides the card: the page's one notice says so.
///
/// The next step is the mockup's, written in the app (the user's decision,
/// 30/11), there from the start: it is a button, and leads nowhere yet.
///
/// Each piece is the app's own, taken as it is, where the mockup is a few
/// points away (the user's rule, 22/11): the card is the featured one
/// (`.featuredCardStyle`, without its sweep of light), with no blur behind
/// it — iOS's glass is for controls —; its name is Tolby's label
/// (`IntelligenceLabel`), without the gradient that slides over the
/// mockup's; the step is a card, its symbol on the app's icon tile
/// (`IconTile`), its detail line a row's (`AppFont.rowDetail`).
struct ProfileSummarySection: View {
    /// A next step the summary offers, under its lines.
    struct Action {
        /// The SF Symbol on its tile.
        let symbol: String
        let title: String
        /// Under the title: where, or why.
        let detail: String
    }

    /// The client's AI summary, where it stands.
    let summary: Loadable<ClientSummary>
    let action: Action

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    /// From one line of the brief to the next: `.callout`'s, at the reader's
    /// text size — the bars stand where its lines will be.
    @ScaledMetric(relativeTo: .callout) private var linePitch: CGFloat = 21

    var body: some View {
        if summary.error == nil {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 12) {
                    IntelligenceLabel {
                        Text("AI summary")
                            .accessibilityAddTraits(.isHeader)
                    }
                    if let summary = summary.value {
                        Text(summary.brief)
                            .font(.callout)
                            .intelligenceReveal(.paragraph)
                    } else {
                        writing
                    }
                }
                // The name and the lines start 4 pt in from the step.
                .padding(.horizontal, 4)

                row(action)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // The mockup's margins inside the card, and under the tabs.
            .padding(EdgeInsets(top: 16, leading: 14, bottom: 14, trailing: 14))
            .featuredCardStyle(sweep: false)
            .padding(.top, 22)
        }
    }

    // MARK: - Writing

    /// "Tolby is writing…" over three bars where the brief's lines will be,
    /// shaped as the reveal's that follow (`IntelligenceReveal
    /// .paragraphBarWidth`). One element for VoiceOver.
    private var writing: some View {
        VStack(alignment: .leading, spacing: 8) {
            IntelligenceWorkingText(String(localized: "Tolby is writing"))
                .font(.subheadline)
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: isMotionPaused)) { context in
                GeometryReader { proxy in
                    VStack(alignment: .leading, spacing: linePitch - 8) {
                        ForEach(0..<3, id: \.self) { index in
                            Capsule()
                                .fill(IntelligenceReveal.loopingReflection(
                                    ofShape: index, at: context.date, paused: isMotionPaused
                                ))
                                .frame(width: IntelligenceReveal.paragraphBarWidth(index, in: proxy.size.width))
                                .frame(height: 8)
                        }
                    }
                    // Each bar at the middle of its line.
                    .padding(.top, (linePitch - 8) / 2)
                }
            }
            .frame(height: linePitch * 3)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "Tolby is writing the summary"))
    }

    /// Whether the bars' reflection rests: when motion would be unwelcome
    /// (Reduce Motion) or unseen (app in the background).
    private var isMotionPaused: Bool {
        reduceMotion || scenePhase != .active
    }

    // MARK: - Step

    /// The next step: its symbol on a white tile, its title over its detail,
    /// a chevron. A button, for what it will open; it does nothing yet.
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

// While the summary is written, then once it is in.
#Preview("Writing, then written") {
    VStack(spacing: 0) {
        ProfileSummarySection(summary: .loading, action: ClientProfileSample.summaryAction)
        ProfileSummarySection(
            summary: .loaded(ClientSummary(
                title: "Diego Ramos, trench client, asking about the Harrington",
                brief: "Bought the Kensington trench on 2 June, 48 regular. "
                    + "Asked last night whether the Harrington comes in black, size 48.",
                prose: "", nextStep: "Tell him the black Harrington in 48 is in stock.", mood: .positive
            )),
            action: ClientProfileSample.summaryAction
        )
    }
    .padding(.horizontal, AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .ambientBackground()
}
