//
//  ProfileHeaderVeil.swift
//  FloorMobile
//

import SwiftUI

/// The veil behind a client profile's header once the page has scrolled, as
/// the mockup draws it ("Fiche client · scrollé"): the page's colour at 97 %
/// over a blur of what scrolls behind, fading out at its bottom edge — so
/// the bar's title and the small actions read over the page that passes
/// under them.
///
/// Ours rather than iOS's scroll edge effect, which the page hides: that one
/// stops at the bar, and the mockup's goes on behind the actions pinned
/// under it.
///
/// In two places, because a veil goes over what scrolls and under the
/// buttons, and the buttons are not all in one layer:
/// - `.bar`, behind the client's name (`ClientProfileView`): from the top of
///   the screen to the bar's bottom, with a fade below it that stops short
///   of the actions as they come up (`ProfileHeaderScroll.veilFade`). Drawn
///   with the header, which stands over the rest of the page, and held at
///   the screen's top as it is drawn (`visualEffect`): over the page, it
///   would cover the name, which goes up into the bar in the page
///   (`ProfileHeaderName`). The bar's own buttons are iOS's, above it.
/// - `.actions`, behind the actions (`ProfileActionsSection`): from the line
///   they pin on — where the bar's veil stops —, over the small buttons and
///   8 pt past them, then fading over 36 pt.
///
/// The two are one veil to the eye. Over the last 24 pt before the actions
/// pin, the bar's fade shortens above them (it would whiten them) while
/// theirs comes in behind them, reaching up to the bar: where one ends the
/// other is as strong, so no line shows between them, and the veil always
/// ends on a fade. Coming in only once the actions were pinned, theirs left
/// a moment with the bar veiled, the actions bare and no fade at all (seen
/// on screen by the user, 22/11).
///
/// Each follows the scroll (`ProfileHeaderScroll`), not a clock, and takes
/// no touch.
struct ProfileHeaderVeil: View {
    /// Where the veil stands.
    enum Place {
        /// Behind the status bar and the navigation bar.
        case bar
        /// Behind the actions pinned under the bar.
        case actions
    }

    /// Under the small actions: 8 pt of veil, then 36 pt of fade.
    private static let actionsMargin: CGFloat = 8
    private static let actionsFade: CGFloat = 36

    let place: Place
    let scroll: ProfileHeaderScroll

    var body: some View {
        switch place {
        case .bar:
            if scroll.veilProgress > 0 {
                let barsHeight = scroll.barsHeight
                veil(height: barsHeight, fade: scroll.veilFade)
                    .frame(width: scroll.visibleSize.width)
                    .opacity(scroll.veilProgress)
                    // To the screen's top-left corner, whatever the page
                    // does: the scroll view's space starts under the bars,
                    // and follows the page when it is pushed.
                    .visualEffect { content, proxy in
                        let origin = proxy.frame(in: .scrollView).origin
                        return content.offset(x: -origin.x, y: -origin.y - barsHeight)
                    }
            }
        case .actions:
            // How near the bar the actions are, over the last stretch the
            // bar's fade covers: 0 further away, 1 once they are pinned.
            let gap = scroll.veilFade
            let presence = 1 - gap / ProfileHeaderScroll.veilFadeLength
            if presence > 0 {
                veil(
                    height: gap + ProfileActionsSection.topInset + ProfileActionLayout.smallHeight + Self.actionsMargin,
                    fade: Self.actionsFade
                )
                // Up to the bar, over what is left between it and the actions.
                .offset(y: -gap)
                .opacity(presence)
            }
        }
    }

    /// A veil `height` high, then `fade` more over which it goes clear.
    private func veil(height: CGFloat, fade: CGFloat) -> some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial)
            Color(.Base.canvas).opacity(0.97)
        }
        .frame(height: height + fade)
        .mask {
            if fade > 0 {
                LinearGradient(
                    stops: [.init(color: .black, location: height / (height + fade)), .init(color: .clear, location: 1)],
                    startPoint: .top, endPoint: .bottom
                )
            } else {
                Rectangle()
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
