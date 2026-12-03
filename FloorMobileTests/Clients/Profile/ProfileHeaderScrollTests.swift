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
    /// under the content's top — 132 pt down the window at rest, under the
    /// bars; its place in the bar, in the window, its middle 84 pt down; the
    /// bars' height.
    private static let nameFrame = CGRect(x: 20, y: 16, width: 353, height: 50)
    private static let landingFrame = CGRect(x: 64, y: 62, width: 194, height: 44)
    private static let barsHeight: CGFloat = 116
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

    @Test("The lines under the name fade over the first half of its journey")
    func linesFadeOverTheFirstHalf() {
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 0) == 0)
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 0.25) == 0.5)
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 0.5) == 1)
        #expect(ProfileHeaderScroll.linesFade(nameProgress: 1) == 1)
    }

    // MARK: - Where the name is drawn

    @Test("At rest, the name is drawn where the page has it, whole")
    func nameAtRestStandsInThePage() {
        let shift = Self.shift(scrolled: 0)
        #expect(shift.offset == .zero)
        #expect(shift.scale == 1)
    }

    @Test("At the end, the name starts where the bar's place does, its middle on the bar's")
    func nameAtTheEndStandsInTheBar() {
        let shift = Self.shift(scrolled: 140)
        // Laid out 132 − 140 = −8 pt down the window; drawn with its middle
        // — 12.5 pt down a 50 pt name at half its size — on the bar's, 84:
        // 71.5 pt down, and 64 − 20 pt to the right.
        #expect(shift.offset == CGSize(width: 44, height: 71.5 + 8))
        #expect(shift.scale == 0.5)
    }

    @Test("Halfway, the name stands halfway: a straight line, its scale at the same pace")
    func nameHalfwayStandsHalfway() {
        let shift = Self.shift(scrolled: 70)
        // Drawn halfway between 132 and 71.5 down the window, laid out at 62.
        #expect(shift.offset == CGSize(width: 22, height: (132 + 71.5) / 2 - 62))
        #expect(shift.scale == 0.75)
    }

    @Test("Past its journey, the name stays in the bar as the page goes on")
    func nameStaysInTheBar() {
        let shift = Self.shift(scrolled: 600)
        // Laid out at 132 − 600; drawn at 71.5 still.
        #expect(shift.offset == CGSize(width: 44, height: 71.5 - (132 - 600)))
        #expect(shift.scale == 0.5)
    }

    @Test("Pulled down, the name goes down with the page")
    func pulledNameGoesDown() {
        let shift = Self.shift(scrolled: -30)
        #expect(shift.offset == .zero)
        #expect(shift.scale == 1)
    }

    @Test("Until the header and the bar's place are measured, the name stays the page's")
    func unmeasuredNameStaysInThePage() {
        let noHeader = ProfileHeaderScroll.nameShift(
            scrolled: 70, identityHeight: 0, nameFrame: Self.nameFrame, barsHeight: Self.barsHeight,
            landingFrame: Self.landingFrame, endScale: Self.endScale
        )
        #expect(noHeader.offset == .zero)
        #expect(noHeader.scale == 1)
        let noLanding = ProfileHeaderScroll.nameShift(
            scrolled: 70, identityHeight: Self.identityHeight, nameFrame: Self.nameFrame, barsHeight: Self.barsHeight,
            landingFrame: .zero, endScale: Self.endScale
        )
        #expect(noLanding.offset == .zero)
        #expect(noLanding.scale == 1)
    }

    @Test("The bar's place may have no height of its own: its width says it was measured")
    func flatLandingIsMeasured() {
        let flatLanding = CGRect(x: 64, y: 84, width: 194, height: 0)
        let shift = ProfileHeaderScroll.nameShift(
            scrolled: 140, identityHeight: Self.identityHeight, nameFrame: Self.nameFrame, barsHeight: Self.barsHeight,
            landingFrame: flatLanding, endScale: Self.endScale
        )
        #expect(shift.offset == Self.shift(scrolled: 140).offset)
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

        scroll.scrolled(to: 35)
        #expect(scroll.linesFade == 0.5)
        #expect(scroll.veilProgress == 0)
        #expect(scroll.veilFade == 24)
        #expect(scroll.actionsProgress == 0)

        scroll.scrolled(to: 152)
        #expect(scroll.linesFade == 1)
        #expect(scroll.veilProgress == 1)
        #expect(scroll.veilFade == 0)
        #expect(scroll.actionsProgress == 0.5)
        #expect(scroll.headerEnd == 164)

        scroll.scrolled(to: -30)
        #expect(scroll.linesFade == 0)
        #expect(scroll.veilProgress == 0)
    }

    @Test("A measure that comes while the page is scrolled sets the values at once")
    func lateMeasureSetsTheValues() {
        let scroll = ProfileHeaderScroll()
        scroll.scrolled(to: 152)
        #expect(scroll.linesFade == 0)
        #expect(scroll.actionsProgress == 0)

        scroll.measure(identityHeight: Self.identityHeight)

        #expect(scroll.linesFade == 1)
        #expect(scroll.actionsProgress == 0.5)
    }

    @Test("A value that does not change is not written again: its readers are not drawn for nothing")
    func unchangedValueIsNotWritten() {
        let scroll = Self.measuredScroll()
        // The lines gone.
        scroll.scrolled(to: 300)

        let told = Mutex(false)
        withObservationTracking {
            _ = scroll.linesFade
        } onChange: {
            told.withLock { $0 = true }
        }
        // Further down, they stay gone.
        scroll.scrolled(to: 400)
        #expect(!told.withLock { $0 })

        // Back where they fade, they change.
        scroll.scrolled(to: 20)
        #expect(told.withLock { $0 })
    }

    private static func measuredScroll() -> ProfileHeaderScroll {
        let scroll = ProfileHeaderScroll()
        scroll.measure(identityHeight: identityHeight)
        scroll.measure(landingFrame: landingFrame)
        return scroll
    }

    private static func shift(scrolled: CGFloat) -> (offset: CGSize, scale: CGFloat) {
        ProfileHeaderScroll.nameShift(
            scrolled: scrolled, identityHeight: identityHeight, nameFrame: nameFrame, barsHeight: barsHeight,
            landingFrame: landingFrame, endScale: endScale
        )
    }
}
