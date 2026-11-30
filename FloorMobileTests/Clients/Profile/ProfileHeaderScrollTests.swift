//
//  ProfileHeaderScrollTests.swift
//  FloorMobileTests
//

import CoreGraphics
import Foundation
import Observation
import Synchronization
import Testing
@testable import FloorMobile

/// What a client profile's header does as the page scrolls: each of its
/// values at the scroll's key distances, where the name stands on its way
/// into the bar, where a scroll comes to rest, and what the views are told.
@Suite("Profile header scroll")
@MainActor
struct ProfileHeaderScrollTests {
    /// The header above the actions.
    private static let identityHeight: CGFloat = 140
    /// The name in the page's content, 20 pt from the screen's edge, 16 pt
    /// under the content's top; its place in the bar, in the window; the
    /// bars' height; and a layer that starts 10 pt down the window, so a
    /// measure left in the wrong space shows.
    private static let restNameFrame = CGRect(x: 20, y: 16, width: 353, height: 50)
    private static let landingFrame = CGRect(x: 64, y: 62, width: 194, height: 44)
    private static let barsHeight: CGFloat = 116
    private static let overlayOrigin = CGPoint(x: 0, y: 10)
    private static let endScale: CGFloat = 0.5

    // MARK: - The name's journey

    @Test("The name travels over the scroll that brings the actions to the bar")
    func nameTravelsUntilTheActionsReachTheBar() {
        #expect(ProfileHeaderScroll.nameProgress(offset: 0, identityHeight: Self.identityHeight) == 0)
        #expect(ProfileHeaderScroll.nameProgress(offset: 70, identityHeight: Self.identityHeight) == 0.5)
        #expect(ProfileHeaderScroll.nameProgress(offset: 140, identityHeight: Self.identityHeight) == 1)
        #expect(ProfileHeaderScroll.nameProgress(offset: 400, identityHeight: Self.identityHeight) == 1)
        // Pulled down past the top.
        #expect(ProfileHeaderScroll.nameProgress(offset: -40, identityHeight: Self.identityHeight) == 0)
    }

    @Test("A header not measured yet leaves the name in its place")
    func unmeasuredHeaderLeavesTheName() {
        #expect(ProfileHeaderScroll.nameProgress(offset: 300, identityHeight: 0) == 0)
    }

    @Test("The name travels once both its places are measured, wherever its layer starts")
    func nameTravelsOnceBothPlacesAreMeasured() {
        #expect(!ProfileHeaderScroll.nameTravels(restNameFrame: .zero, landingFrame: Self.landingFrame))
        #expect(!ProfileHeaderScroll.nameTravels(restNameFrame: Self.restNameFrame, landingFrame: .zero))
        #expect(ProfileHeaderScroll.nameTravels(restNameFrame: Self.restNameFrame, landingFrame: Self.landingFrame))
        // The bar's place may have no height of its own: its width says it
        // was measured.
        let flatLanding = CGRect(x: 64, y: 84, width: 194, height: 0)
        #expect(ProfileHeaderScroll.nameTravels(restNameFrame: Self.restNameFrame, landingFrame: flatLanding))
    }

    @Test("The lines under the name fade over the first half of its journey")
    func linesFadeOverTheFirstHalf() {
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 0) == 0)
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 0.25) == 0.5)
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 0.5) == 1)
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 1) == 1)
    }

    // MARK: - Where the name stands

    @Test("At rest, the name stands where the page has it, whole")
    func nameAtRestStandsInThePage() {
        let placement = Self.placement(progress: 0)
        // The content starts under the bars; the layer, 10 pt down.
        #expect(placement.origin == CGPoint(x: 20, y: 116 + 16 - 10))
        #expect(placement.scale == 1)
    }

    @Test("At the end, the name starts where the bar's place does, its middle on the bar's")
    func nameAtTheEndStandsInTheBar() {
        let placement = Self.placement(progress: 1)
        // Its middle — 25 pt down a 50 pt name at half its size — on the
        // bar place's, 84 in the window, 74 in the layer.
        #expect(placement.origin == CGPoint(x: 64, y: 84 - 12.5 - 10))
        #expect(placement.scale == 0.5)
    }

    @Test("Halfway, the name stands halfway: a straight line, its scale at the same pace")
    func nameHalfwayStandsHalfway() {
        let start = Self.placement(progress: 0).origin
        let end = Self.placement(progress: 1).origin
        let placement = Self.placement(progress: 0.5)
        #expect(placement.origin == CGPoint(x: (start.x + end.x) / 2, y: (start.y + end.y) / 2))
        #expect(placement.scale == 0.75)
    }

    @Test("Pulled down, the name goes down with the page")
    func pulledNameGoesDown() {
        let rest = Self.placement(progress: 0).origin
        let pulled = Self.placement(progress: 0, pull: 30).origin
        #expect(pulled == CGPoint(x: rest.x, y: rest.y + 30))
    }

    // MARK: - The veil

    @Test("The bar's veil comes in late: from 70 % of the name's journey to its end")
    func veilComesInLate() {
        #expect(ProfileHeaderScroll.veilProgress(offset: 0, identityHeight: Self.identityHeight) == 0)
        #expect(ProfileHeaderScroll.veilProgress(offset: 98, identityHeight: Self.identityHeight) == 0)
        // 90 % of the way: (0.9 − 0.7) × 3.4.
        let late = ProfileHeaderScroll.veilProgress(offset: 126, identityHeight: Self.identityHeight)
        #expect(abs(late - 0.68) < 0.0001)
        #expect(ProfileHeaderScroll.veilProgress(offset: 140, identityHeight: Self.identityHeight) == 1)
        #expect(ProfileHeaderScroll.veilProgress(offset: 300, identityHeight: Self.identityHeight) == 1)
        // Pulled down past the top: no veil.
        #expect(ProfileHeaderScroll.veilProgress(offset: -30, identityHeight: Self.identityHeight) == 0)
    }

    @Test("A header not measured yet has no veil")
    func unmeasuredHeaderHasNoVeil() {
        #expect(ProfileHeaderScroll.veilProgress(offset: 300, identityHeight: 0) == 0)
    }

    @Test("The veil's fade is cut to what is left between the bar and the actions")
    func fadeNeverReachesOverTheActions() {
        // Far from the bar: the whole fade.
        #expect(ProfileHeaderScroll.veilFade(offset: 0, identityHeight: Self.identityHeight) == 24)
        #expect(ProfileHeaderScroll.veilFade(offset: 116, identityHeight: Self.identityHeight) == 24)
        // In the last 24 pt: the distance left.
        #expect(ProfileHeaderScroll.veilFade(offset: 130, identityHeight: Self.identityHeight) == 10)
        // Pinned, and past it: none.
        #expect(ProfileHeaderScroll.veilFade(offset: 140, identityHeight: Self.identityHeight) == 0)
        #expect(ProfileHeaderScroll.veilFade(offset: 300, identityHeight: Self.identityHeight) == 0)
    }

    @Test("A header not measured yet keeps the whole fade")
    func unmeasuredHeaderKeepsTheFade() {
        #expect(ProfileHeaderScroll.veilFade(offset: 50, identityHeight: 0) == 24)
    }

    // MARK: - The actions

    @Test("The actions stay large until they reach the bar, then go small over 24 pt")
    func actionsGoSmallUnderTheBar() {
        #expect(ProfileHeaderScroll.actionsProgress(offset: 0, identityHeight: Self.identityHeight) == 0)
        #expect(ProfileHeaderScroll.actionsProgress(offset: 140, identityHeight: Self.identityHeight) == 0)
        #expect(ProfileHeaderScroll.actionsProgress(offset: 152, identityHeight: Self.identityHeight) == 0.5)
        #expect(ProfileHeaderScroll.actionsProgress(offset: 164, identityHeight: Self.identityHeight) == 1)
        #expect(ProfileHeaderScroll.actionsProgress(offset: 900, identityHeight: Self.identityHeight) == 1)
    }

    @Test("A header not measured yet keeps the actions large, and has no end")
    func unmeasuredHeaderKeepsTheActionsLarge() {
        #expect(ProfileHeaderScroll.actionsProgress(offset: 300, identityHeight: 0) == 0)
        #expect(ProfileHeaderScroll.headerEnd(identityHeight: 0) == 0)
    }

    @Test("The header's animations end 24 pt after the actions reach the bar")
    func headerEndsAfterTheActionsTravel() {
        #expect(ProfileHeaderScroll.headerEnd(identityHeight: Self.identityHeight) == 164)
    }

    // MARK: - Where a scroll rests

    @Test("A scroll that stops outside the header's animations stays where it stops", arguments: [-20, 0, 164, 500] as [CGFloat])
    func scrollOutsideTheAnimationsStands(target: CGFloat) {
        for velocity: CGFloat in [-1, 0, 1] {
            #expect(ProfileHeaderScroll.restingOffset(target: target, velocity: velocity, end: 164) == target)
        }
    }

    @Test("A scroll let go with speed goes on the way it was going")
    func scrollWithSpeedGoesOn() {
        #expect(ProfileHeaderScroll.restingOffset(target: 30, velocity: 1, end: 164) == 164)
        #expect(ProfileHeaderScroll.restingOffset(target: 140, velocity: -1, end: 164) == 0)
    }

    @Test("A scroll let go without speed goes to the nearer end")
    func scrollWithoutSpeedGoesToTheNearerEnd() {
        #expect(ProfileHeaderScroll.restingOffset(target: 60, velocity: 0, end: 164) == 0)
        #expect(ProfileHeaderScroll.restingOffset(target: 82, velocity: 0, end: 164) == 0)
        #expect(ProfileHeaderScroll.restingOffset(target: 100, velocity: 0, end: 164) == 164)
    }

    @Test("A header not measured yet moves no scroll")
    func unmeasuredHeaderMovesNoScroll() {
        #expect(ProfileHeaderScroll.restingOffset(target: 60, velocity: 1, end: 0) == 60)
    }

    // MARK: - What the views read

    @Test("Scrolling sets the values from the measures")
    func scrollingSetsTheValues() {
        let scroll = Self.measuredScroll()
        #expect(scroll.nameTravels)

        scroll.scrolled(to: 35)
        #expect(scroll.nameProgress == 0.25)
        #expect(scroll.linesFade == 0.5)
        #expect(scroll.veilProgress == 0)
        #expect(scroll.veilFade == 24)
        #expect(scroll.actionsProgress == 0)

        scroll.scrolled(to: 152)
        #expect(scroll.nameProgress == 1)
        #expect(scroll.linesFade == 1)
        #expect(scroll.veilProgress == 1)
        #expect(scroll.veilFade == 0)
        #expect(scroll.actionsProgress == 0.5)
        #expect(scroll.headerEnd == 164)

        scroll.scrolled(to: -30)
        #expect(scroll.nameProgress == 0)
        #expect(scroll.namePull == 30)
    }

    @Test("A measure that comes while the page is scrolled sets the values at once")
    func lateMeasureSetsTheValues() {
        let scroll = ProfileHeaderScroll()
        scroll.scrolled(to: 152)
        #expect(scroll.nameProgress == 0)
        #expect(scroll.actionsProgress == 0)

        scroll.measure(identityHeight: Self.identityHeight)

        #expect(scroll.nameProgress == 1)
        #expect(scroll.actionsProgress == 0.5)
    }

    @Test("The name travels once the second of its places is measured")
    func nameTravelsOnceTheSecondPlaceComes() {
        let scroll = ProfileHeaderScroll()
        scroll.measure(restNameFrame: Self.restNameFrame)
        #expect(!scroll.nameTravels)

        scroll.measure(landingFrame: Self.landingFrame)
        #expect(scroll.nameTravels)
    }

    @Test("A value that does not change is not written again: its readers are not drawn for nothing")
    func unchangedValueIsNotWritten() {
        let scroll = Self.measuredScroll()
        // The name in the bar.
        scroll.scrolled(to: 300)

        let told = Mutex(false)
        withObservationTracking {
            _ = scroll.nameProgress
        } onChange: {
            told.withLock { $0 = true }
        }
        // Further down, the name stays as it is.
        scroll.scrolled(to: 400)
        #expect(!told.withLock { $0 })

        // Back into its journey, it changes.
        scroll.scrolled(to: 70)
        #expect(told.withLock { $0 })
    }

    @Test("A scroll that never pulls the page down never writes the pull")
    func pullIsNotWrittenWhileScrolling() {
        let scroll = Self.measuredScroll()

        let told = Mutex(false)
        withObservationTracking {
            _ = scroll.namePull
        } onChange: {
            told.withLock { $0 = true }
        }
        for offset: CGFloat in [10, 70, 200] {
            scroll.scrolled(to: offset)
        }
        #expect(!told.withLock { $0 })
    }

    private static func measuredScroll() -> ProfileHeaderScroll {
        let scroll = ProfileHeaderScroll()
        scroll.measure(identityHeight: identityHeight)
        scroll.measure(restNameFrame: restNameFrame)
        scroll.measure(landingFrame: landingFrame)
        return scroll
    }

    private static func placement(progress: CGFloat, pull: CGFloat = 0) -> (origin: CGPoint, scale: CGFloat) {
        ProfileHeaderScroll.namePlacement(
            progress: progress, pull: pull, restNameFrame: restNameFrame, barsHeight: barsHeight,
            landingFrame: landingFrame, overlayOrigin: overlayOrigin, endScale: endScale
        )
    }
}
