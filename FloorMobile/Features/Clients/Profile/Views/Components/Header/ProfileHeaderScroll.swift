//
//  ProfileHeaderScroll.swift
//  FloorMobile
//

import Observation
import SwiftUI

/// What a client profile's header does as the page scrolls: the sizes and
/// places measured on screen, and the values the scroll sets from them — how
/// far the client's name has travelled from the page into the bar, how far
/// the lines under it have faded, how far the bar's veil has come in and how
/// far below the bar it fades, and how small the four actions have gone.
///
/// One name, not two that cross: the name the page shows at rest is the one
/// that ends in the bar (`ProfileHeaderName`), as the app's prototype moves
/// it. Two names, one fading out in the page as the other came into the bar,
/// read as a jump. It goes in a straight line — up, sideways and smaller at
/// one pace — rather than the prototype's sideways-then-up; the lines under
/// it fade slowly and blur; the bar's veil comes in late, as the
/// prototype's: early, it whitened the page under a name still large (all
/// the user's choices, tried on screen, 29/11).
///
/// Everything follows the distance scrolled from rest
/// (`ScrollGeometry.offsetFromRest`), never a clock: a finger that stops
/// halfway leaves each of them halfway, and a scroll that would stop there
/// goes on to an end (`restingOffset`). And nothing here changes the scroll
/// view's insets: changing them while a finger scrolls stops the scroll
/// (tried on iOS 27.2, 22/11).
///
/// The name alone does not read the offset told here: it is moved as it is
/// drawn (`visualEffect`), from its own place in the page at that moment
/// (`nameShift`), so it never lags a frame behind the page under it.
///
/// A type rather than the page's own `@State`: six views read it — the page
/// (`ClientProfileView`) and the name's landing place in its bar, the name
/// (`ProfileHeaderName`), the lines under the name
/// (`ProfileIdentitySection`), the actions (`ProfileActionsSection`) and the
/// veil (`ProfileHeaderVeil`) — and, held by the page, every change of the
/// scroll would draw the whole page again. Here each value is stored, and
/// written only when it changes: a view is drawn again only while its own
/// transition runs. The rules are static and pure, tested without a view
/// (`ProfileHeaderScrollTests`).
///
/// With the header's views (`Views/Components/Header/`), not in `Models/`: it
/// says nothing of a client, only how their header folds on screen — as
/// `SearchPages` sits with `PagedSearchList`.
@Observable
final class ProfileHeaderScroll {
    /// What the actions lose once under the bar — from 68 to 44 pt — and the
    /// scroll over which they lose it: their bottom edge goes up with the
    /// content.
    nonisolated static let actionsTravel: CGFloat = 24
    /// How far the bar's veil fades below the bar, at most.
    nonisolated static let veilFadeLength: CGFloat = 24
    /// The page's content as a space to measure in: set on the page's stack
    /// past its side margins (`ClientProfileView`), so a frame measured in it
    /// stays put as the page scrolls, and its x is the screen's. Read from
    /// the `Sendable` closure of `visualEffect` (`ProfileHeaderName`):
    /// computed and `nonisolated`, as `NamedCoordinateSpace` is not
    /// `Sendable` and cannot be a stored one.
    nonisolated static var contentSpace: NamedCoordinateSpace { .named("ProfileHeaderScroll.content") }

    /// The height of all that stands above the actions — the name, the lines
    /// under it, the space around them: the scroll that brings the actions
    /// to the bar, and the name's whole journey; 0 until it is measured.
    private(set) var identityHeight: CGFloat = 0
    /// The frame of the name's place in the bar, in the window: where iOS
    /// puts a title, after the back button, in the middle of the bar's
    /// height; empty until it is measured.
    private(set) var landingFrame: CGRect = .zero
    /// The height of the status bar and the navigation bar: the bar's veil
    /// covers them, and the content starts below them at rest.
    var barsHeight: CGFloat = 0
    /// The page's size between the bars.
    var visibleSize: CGSize = .zero

    /// From 0, the lines under the name whole, to 1, gone.
    private(set) var linesFade: CGFloat = 0
    /// From 0, no veil behind the bar, to 1, the veil in place.
    private(set) var veilProgress: CGFloat = 0
    /// How far the bar's veil fades below the bar: `veilFadeLength`, less as
    /// the actions come up to it — it never reaches over them.
    private(set) var veilFade = ProfileHeaderScroll.veilFadeLength
    /// From 0, the actions large as they reach the bar, to 1, small.
    private(set) var actionsProgress: CGFloat = 0

    /// The distance scrolled from rest, as last told. Not observed: the
    /// views read the values it sets, not the offset itself.
    @ObservationIgnored private var offset: CGFloat = 0

    /// Where the header's animations end, from the page's rest position; 0
    /// until the header is measured.
    var headerEnd: CGFloat {
        Self.headerEnd(identityHeight: identityHeight)
    }

    /// Takes the height of all that stands above the actions, measured on
    /// screen.
    func measure(identityHeight: CGFloat) {
        guard identityHeight != self.identityHeight else { return }
        self.identityHeight = identityHeight
        update()
    }

    /// Takes the frame of the name's place in the bar, measured on screen.
    /// It sets no value: the name reads it as it is drawn (`nameShift`).
    func measure(landingFrame: CGRect) {
        guard landingFrame != self.landingFrame else { return }
        self.landingFrame = landingFrame
    }

    /// Takes the distance the page has scrolled from rest.
    func scrolled(to offset: CGFloat) {
        self.offset = offset
        update()
    }

    /// Works the values out again, and writes those that changed: an
    /// `@Observable` tells its readers of every write, even of the same
    /// value.
    private func update() {
        let nameProgress = Self.nameProgress(offset: offset, identityHeight: identityHeight)
        write(\.linesFade, Self.linesFade(nameProgress: nameProgress))
        write(\.veilProgress, Self.veilProgress(offset: offset, identityHeight: identityHeight))
        write(\.veilFade, Self.veilFade(offset: offset, identityHeight: identityHeight))
        write(\.actionsProgress, Self.actionsProgress(offset: offset, identityHeight: identityHeight))
    }

    private func write<Value: Equatable>(_ keyPath: ReferenceWritableKeyPath<ProfileHeaderScroll, Value>, _ value: Value) {
        guard self[keyPath: keyPath] != value else { return }
        self[keyPath: keyPath] = value
    }

    // MARK: - Rules

    /// How far the name has travelled: over the scroll that brings the
    /// actions to the bar, so it lands as they arrive under it. Nothing
    /// while the header is not measured.
    nonisolated static func nameProgress(offset: CGFloat, identityHeight: CGFloat) -> CGFloat {
        guard identityHeight > 0 else { return 0 }
        return unit(offset / identityHeight)
    }

    /// How far the lines under the name have faded: over the first half of
    /// the name's journey — over a fifth, the prototype's, they went too
    /// soon (the user, 29/11).
    nonisolated static func linesFade(nameProgress: CGFloat) -> CGFloat {
        unit(2 * nameProgress)
    }

    /// How far the bar's veil has come in: from 70 % of the name's journey,
    /// all of it as the actions reach the bar — the prototype's
    /// `(k − 0.7) × 3.4`. Until then only the name, and the lines fading
    /// under it, pass under the bar, and the page's background shows
    /// through. Nothing while the header is not measured.
    nonisolated static func veilProgress(offset: CGFloat, identityHeight: CGFloat) -> CGFloat {
        guard identityHeight > 0 else { return 0 }
        return unit((offset / identityHeight - 0.7) * 3.4)
    }

    /// How far the bar's veil fades below the bar: `veilFadeLength`, cut to
    /// what is left between the bar and the actions as they come up — over
    /// them, it would whiten their top just before they pin. All of it while
    /// the header is not measured.
    nonisolated static func veilFade(offset: CGFloat, identityHeight: CGFloat) -> CGFloat {
        guard identityHeight > 0 else { return veilFadeLength }
        return min(max(identityHeight - offset, 0), veilFadeLength)
    }

    /// How small the actions have gone: large until they reach the bar,
    /// small `actionsTravel` further. Large while the header is not measured.
    nonisolated static func actionsProgress(offset: CGFloat, identityHeight: CGFloat) -> CGFloat {
        guard identityHeight > 0 else { return 0 }
        return unit((offset - identityHeight) / actionsTravel)
    }

    /// Where the header's animations end: the actions under the bar, and
    /// small. 0 while the header is not measured.
    nonisolated static func headerEnd(identityHeight: CGFloat) -> CGFloat {
        identityHeight > 0 ? identityHeight + actionsTravel : 0
    }

    /// How far the name is moved from where the page lays it out, and its
    /// scale from its top-leading corner: what it is drawn with
    /// (`ProfileHeaderName`).
    ///
    /// `scrolled` is how far the page has gone up, read from the name's own
    /// place as it is drawn; `nameFrame`, where the page lays the name out in
    /// its content (`contentSpace`, whose x is the screen's), which starts
    /// below the bars at rest; `landingFrame`, the bar's place, in the
    /// window. Over the name's journey (`nameProgress`) it goes in a straight
    /// line from its place at rest to the bar's — its left edge the place's,
    /// its middle the bar's, `endScale` of its size —, its scale at the same
    /// pace, and the page's own scroll made up for, so it stays in the bar
    /// past its journey. Pulled down, it goes down with the page. Not moved
    /// while the header or the bar's place is not measured: it stays the
    /// page's.
    nonisolated static func nameShift(
        scrolled: CGFloat, identityHeight: CGFloat, nameFrame: CGRect, barsHeight: CGFloat,
        landingFrame: CGRect, endScale: CGFloat
    ) -> (offset: CGSize, scale: CGFloat) {
        guard identityHeight > 0, landingFrame.width > 0 else { return (.zero, 1) }
        let progress = nameProgress(offset: scrolled, identityHeight: identityHeight)
        let journey = CGSize(
            width: landingFrame.minX - nameFrame.minX,
            height: landingFrame.midY - nameFrame.height * endScale / 2 - (barsHeight + nameFrame.minY)
        )
        return (
            CGSize(width: journey.width * progress, height: max(scrolled, 0) + journey.height * progress),
            1 + (endScale - 1) * progress
        )
    }

    /// Where a scroll comes to rest: never in the middle of the header's
    /// animations. A scroll that would stop between rest and `end` goes on
    /// the way it was going — or, let go without speed, to the nearer of the
    /// two, as iOS's own large title does. Anywhere else, `target` stands.
    /// Positions count from rest, as `ScrollTargetBehavior` gives them.
    nonisolated static func restingOffset(target: CGFloat, velocity: CGFloat, end: CGFloat) -> CGFloat {
        guard end > 0, target > 0, target < end else { return target }
        if velocity > 0 { return end }
        if velocity < 0 { return 0 }
        return target > end / 2 ? end : 0
    }

    private nonisolated static func unit(_ value: CGFloat) -> CGFloat {
        min(max(value, 0), 1)
    }
}

/// Where a scroll of the profile comes to rest: never in the middle of the
/// header's animations (`ProfileHeaderScroll.restingOffset`, which decides —
/// this only hands it what iOS knows of the scroll).
///
/// iOS's own tool for it (`scrollTargetBehavior`): it is asked as the finger
/// lifts, and the scroll settles where it says. Its positions count from
/// rest, 0 at rest (checked on iOS 27.2, 22/11).
nonisolated struct ProfileHeaderSnap: ScrollTargetBehavior {
    /// Where the header's animations end, from rest; 0 while the header is
    /// not measured, and no scroll is moved.
    let end: CGFloat

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        target.rect.origin.y = ProfileHeaderScroll.restingOffset(
            target: target.rect.minY, velocity: context.velocity.dy, end: end
        )
    }
}
