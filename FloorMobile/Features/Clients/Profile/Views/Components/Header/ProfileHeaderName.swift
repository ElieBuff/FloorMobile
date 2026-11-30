//
//  ProfileHeaderName.swift
//  FloorMobile
//

import SwiftUI

/// The client's name at the top of their profile, large in the page, then,
/// as the page scrolls, the same text going up into the bar, smaller, until
/// it is the bar's title — one name, not two that cross
/// (`ProfileHeaderScroll`, which says why and sets the pace).
///
/// In two places, as `ProfileHeaderVeil` is:
/// - `.inPage`, in `ProfileIdentitySection`: the name's room in the page. It
///   measures where the name stands at rest, and stays the page's heading
///   for VoiceOver, at its rank. Once the name travels, it draws nothing.
/// - `.travelling`, over the page (`ClientProfileView`): the name drawn, from
///   its place in the page to the bar's. Over the page and its veil, under
///   the bar's buttons, which are iOS's. Not in the page's stack: a lazy
///   stack lets go of its first row once the page has scrolled far, and the
///   name would leave the bar with it.
///
/// The page's name shows until the travelling one can be placed — both its
/// places measured (`nameTravels`) —, so a page never opens with no name,
/// nor with two.
///
/// One line, shrunk down to 70 % before it is cut: a name on two lines
/// could not become the bar's one line (the user's choice, 29/11). A long
/// name, already shrunk in the page, lands smaller than the bar's 20 pt —
/// seen on screen, and kept.
struct ProfileHeaderName: View {
    /// Where the name stands.
    enum Place {
        /// Its room in the page.
        case inPage
        /// Over the page, on its way from the page to the bar.
        case travelling
    }

    let name: String
    let place: Place
    let scroll: ProfileHeaderScroll

    /// The name's size in the page, the mockup's, at the reader's text size.
    /// Numbers of this header and not a role of `AppFont`: no other screen
    /// writes a name so (the user's decision, 22/11).
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 42
    /// Its size in the bar, iOS's for an inline title (`.title3`), at the
    /// reader's text size: what the name shrinks to.
    @ScaledMetric(relativeTo: .title3) private var barSize: CGFloat = 20

    var body: some View {
        switch place {
        case .inPage:
            text
                .foregroundStyle(scroll.nameTravels ? Color.clear : Color(.Base.ink))
                .accessibilityAddTraits(.isHeader)
                .onGeometryChange(for: CGRect.self) {
                    $0.frame(in: ProfileHeaderScroll.contentSpace)
                } action: { frame in
                    scroll.measure(restNameFrame: frame)
                }
        case .travelling:
            if scroll.nameTravels {
                let placement = scroll.namePlacement(endScale: barSize / size)
                text
                    .foregroundStyle(Color(.Base.ink))
                    // The page's width and height for it, so it shrinks and
                    // is cut as the page's own would be.
                    .frame(width: scroll.restNameFrame.width, height: scroll.restNameFrame.height, alignment: .leading)
                    .scaleEffect(placement.scale, anchor: .topLeading)
                    .offset(x: placement.origin.x, y: placement.origin.y)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .onGeometryChange(for: CGPoint.self) { $0.frame(in: .global).origin } action: { origin in
                        scroll.measure(overlayOrigin: origin)
                    }
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    // The page's name is the heading, and the bar's place
                    // once the name is there (`ClientProfileView`).
                    .accessibilityHidden(true)
            }
        }
    }

    /// The name as the mockup writes it, on one line.
    private var text: some View {
        Text(name)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.8)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}
