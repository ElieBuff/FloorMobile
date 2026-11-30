//
//  ProfileIdentitySection.swift
//  FloorMobile
//

import SwiftUI
import UIKit

/// Who the client is, at the top of their profile: their name, large, the
/// line of their store and advisor, then their tags — their segment in its
/// colours, "Recent", and the brand's number for them, which a touch copies.
/// As the mockup draws it ("Fiche client — Profile").
///
/// Plain content of the page (`ClientProfileView`), not the bar's large
/// title: iOS's own does not go with actions pinned under the bar (they stay
/// put while it folds, then jump — tried on iOS 27.2, 22/11). The name here
/// is only its room and its heading: the name seen is drawn over the page,
/// and travels from here into the bar (`ProfileHeaderName`).
///
/// As it goes, the store line and the tags fade and blur over the first
/// half of its journey (`ProfileHeaderScroll.linesFade`): the name rises
/// slower than the page, and the lines would run into it.
///
/// Measures its own height for the scroll's rules (`ProfileHeaderScroll`):
/// the scroll that brings the actions to the bar.
struct ProfileIdentitySection: View {
    /// Between the name, the store line and the tags.
    private static let spacing: CGFloat = 8
    /// Beside the text, inside the page's own inset.
    private static let sideInset: CGFloat = 4
    /// Above the name, as the mockup draws it.
    private static let topInset: CGFloat = 16
    /// Before the actions: the mockup's 14 pt, less what the actions stand
    /// down by in their own slot.
    private static let bottomInset: CGFloat = 14 - ProfileActionsSection.topInset
    /// The copy icon, as drawn.
    private static let copyIconSize: CGFloat = 16

    /// How many times the number was copied: each one is felt, the only
    /// sign a copy gives.
    @State private var copies = 0

    let name: String
    let storeLine: String
    /// The client's segment, for its tag; `nil` without one.
    let segment: ClientSegment?
    /// Whether the client is among the associate's recent ones.
    let isRecent: Bool
    /// The brand's number for the client.
    let clientNumber: String
    let scroll: ProfileHeaderScroll

    var body: some View {
        VStack(alignment: .leading, spacing: Self.spacing) {
            ProfileHeaderName(name: name, place: .inPage, scroll: scroll)

            Group {
                Text(storeLine)
                    .font(.subheadline)
                    .foregroundStyle(Color(.OnSurface.textSecondary))

                tags
            }
            .opacity(1 - scroll.linesFade)
            .blur(radius: 8 * scroll.linesFade)
            .offset(y: -5 * scroll.linesFade)
            // Gone, the number's copy button takes no touch.
            .allowsHitTesting(scroll.linesFade < 1)
        }
        .padding(.horizontal, Self.sideInset)
        .padding(.top, Self.topInset)
        .padding(.bottom, Self.bottomInset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
            scroll.measure(identityHeight: height)
        }
    }

    /// The segment in its colours — no tag for one the console has not
    /// coloured, as in the list (`ClientRow`) —, "Recent", then the number.
    private var tags: some View {
        HStack(spacing: Self.spacing) {
            if let segment, let colors = segment.tagColors {
                Text(segment.code)
                    .tagStyle(.medium, background: colors.background, foreground: colors.foreground)
            }
            if isRecent {
                Text("Recent")
                    .tagStyle(.medium, background: Color(.Base.paper), foreground: Color(.Base.ink))
            }
            copyNumberButton
        }
        // The mockup's row: the 44 pt of the number's button, the tags in its
        // middle — 17 pt under the store line, 23 over the actions.
        .frame(minHeight: 44)
    }

    /// The number and a copy icon: a touch on either puts the number on the
    /// pasteboard, confirmed by a tap in the hand — nothing on screen says
    /// it. The icon's 44 pt target leaves the line's height alone
    /// (`.tapTarget`).
    private var copyNumberButton: some View {
        Button {
            UIPasteboard.general.string = clientNumber
            copies += 1
        } label: {
            HStack(spacing: 6) {
                Text("ID \(clientNumber)")
                    .appFont(.rowDetail)
                Image(systemName: "square.on.square")
                    .font(.footnote)
                    .tapTarget(drawnSize: Self.copyIconSize)
            }
            .foregroundStyle(Color(.OnSurface.textSecondary))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: copies)
        .accessibilityLabel(String(localized: "Copy client ID \(clientNumber)"))
    }
}

// MARK: - Previews

// The mockup's client, then a name long enough to be shrunk and cut, and a
// client without a segment nor a recent view. Alone, with no bar to land
// in, the name stays in the page.
#Preview("Names") {
    VStack(spacing: 0) {
        ProfileIdentitySection(
            name: "Diego RAMOS", storeLine: "Regent Street · Advisor Max Lenval",
            segment: ClientSegment(code: "Connoisseur", backgroundColorHex: "#1454603D", textColorHex: "#123F48", rank: 0),
            isRecent: true, clientNumber: "1000133341", scroll: ProfileHeaderScroll()
        )
        ProfileIdentitySection(
            name: "Alexandra MONTGOMERY-FITZGERALD", storeLine: "Regent Street · Advisor Max Lenval",
            segment: nil, isRecent: false, clientNumber: "1000133342", scroll: ProfileHeaderScroll()
        )
    }
    .padding(.horizontal, AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .ambientBackground()
}
