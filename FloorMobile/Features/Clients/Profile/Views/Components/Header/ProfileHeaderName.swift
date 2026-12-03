//
//  ProfileHeaderName.swift
//  FloorMobile
//

import SwiftUI

/// The client's name at the top of their profile, large in the page, then,
/// as the page scrolls, going up into the bar, smaller, until it is the
/// bar's title — one name, not two that cross (`ProfileHeaderScroll`, which
/// says why and sets the pace).
///
/// One view, laid out in the page (`ProfileIdentitySection`) and drawn where
/// the scroll has it: iOS's tool for an effect that follows a view's place
/// in a scroll (`visualEffect`). The name reads its own place as it is drawn
/// and is moved from it (`ProfileHeaderScroll.nameShift`), so it and the
/// page under it are always in step — no copy over the page, no room kept
/// for one. For that it must stay drawn however far the page goes: the
/// header is not in the page's lazy stack, which lets go of its first rows
/// (`ClientProfileView`); and the bar's veil is under it, not over the page
/// (`ProfileHeaderVeil`) — both seen on iOS 27.2, 30/11.
///
/// The page's heading for VoiceOver, at its rank.
///
/// One line, shrunk down to 70 % before it is cut: a name on two lines
/// could not become the bar's one line (the user's choice, 29/11). A long
/// name, already shrunk in the page, lands smaller than the bar's 20 pt —
/// seen on screen, and kept.
struct ProfileHeaderName: View {
    let name: String
    let scroll: ProfileHeaderScroll

    /// The name's size in the page, the mockup's, at the reader's text size.
    /// Numbers of this header and not a role of `AppFont`: no other screen
    /// writes a name so (the user's decision, 22/11).
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 42
    /// Its size in the bar, iOS's for an inline title (`.title3`), at the
    /// reader's text size: what the name shrinks to.
    @ScaledMetric(relativeTo: .title3) private var barSize: CGFloat = 20

    var body: some View {
        // Read here, not in the effect: the effect's closure is `Sendable`,
        // and these change only when the page is measured again.
        let identityHeight = scroll.identityHeight
        let barsHeight = scroll.barsHeight
        let landingFrame = scroll.landingFrame
        let endScale = barSize / size
        Text(name)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.8)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Color(.Base.ink))
            .accessibilityAddTraits(.isHeader)
            .visualEffect { content, proxy in
                // Where the page lays the name out, as it is drawn. The
                // scroll view's space starts where the content does at rest,
                // under the bars, and follows the page when it is pushed.
                let nameFrame = proxy.frame(in: ProfileHeaderScroll.contentSpace)
                let shift = ProfileHeaderScroll.nameShift(
                    scrolled: nameFrame.minY - proxy.frame(in: .scrollView).minY,
                    identityHeight: identityHeight, nameFrame: nameFrame, barsHeight: barsHeight,
                    landingFrame: landingFrame, endScale: endScale
                )
                return content
                    .scaleEffect(shift.scale, anchor: .topLeading)
                    .offset(shift.offset)
            }
    }
}
