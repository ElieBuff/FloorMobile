//
//  ProfileActionLayoutTests.swift
//  FloorMobileTests
//

import CoreGraphics
import Testing
@testable import FloorMobile

/// Where a profile's action button puts its icon and its word as it goes
/// from large to small: the two ends the mockups draw, and the way between
/// them — sideways first, then onto one line.
@Suite("Profile action layout")
struct ProfileActionLayoutTests {
    /// An icon of 20 pt and a word of 50 by 16, in a button 100 pt wide.
    private static let icon = CGSize(width: 20, height: 20)
    private static let word = CGSize(width: 50, height: 16)
    private static let width: CGFloat = 100

    private static func placement(at progress: CGFloat) -> ProfileActionLayout.Placement {
        ProfileActionLayout.placement(progress: progress, icon: icon, word: word, width: width)
    }

    private static func isClose(_ value: CGFloat, to expected: CGFloat) -> Bool {
        abs(value - expected) < 0.001
    }

    // MARK: - The two ends

    @Test("Large, the icon stands over the word, both centred in 68 pt")
    func largeStacksTheIconOverTheWord() {
        let placement = Self.placement(at: 0)

        // 20 + 6 + 16 = 42 pt of content: 13 pt above it.
        #expect(placement.icon == CGPoint(x: 50, y: 23))
        #expect(placement.word == CGPoint(x: 50, y: 47))
    }

    @Test("Small, the icon stands beside the word, both centred in 44 pt")
    func smallPutsTheIconBesideTheWord() {
        let placement = Self.placement(at: 1)

        // The icon at 80 %: 16 + 5 + 50 = 71 pt of content, from 14.5 to 85.5.
        #expect(Self.isClose(placement.icon.x, to: 22.5))
        #expect(Self.isClose(placement.word.x, to: 60.5))
        #expect(placement.icon.y == 22)
        #expect(placement.word.y == 22)
    }

    // MARK: - The way between

    @Test("They go sideways first: at a quarter of the way, neither has come down or up")
    func sidewaysBeforeOntoOneLine() {
        let start = Self.placement(at: 0)
        let quarter = Self.placement(at: 0.25)

        #expect(quarter.icon.y == start.icon.y)
        #expect(quarter.word.y == start.word.y)
        // Already apart.
        #expect(quarter.icon.x < start.icon.x)
        #expect(quarter.word.x > start.word.x)
    }

    @Test("At six tenths of the way they are side by side already, and not yet on one line")
    func sidewaysEndsBeforeTheLine() {
        let end = Self.placement(at: 1)
        let sixTenths = Self.placement(at: 0.6)

        #expect(Self.isClose(sixTenths.icon.x, to: end.icon.x))
        #expect(Self.isClose(sixTenths.word.x, to: end.word.x))
        // The word is still below the icon: they never cross.
        #expect(sixTenths.word.y > sixTenths.icon.y)
        #expect(sixTenths.word.y > end.word.y)
    }

    @Test("A progress outside 0…1 stands at the nearer end", arguments: [(-1.0, 0.0), (2.5, 1.0)])
    func progressIsBounded(outside: Double, end: Double) {
        #expect(Self.placement(at: outside) == Self.placement(at: end))
        #expect(ProfileActionLayout.height(at: outside) == ProfileActionLayout.height(at: end))
        #expect(ProfileActionLayout.iconScale(at: outside) == ProfileActionLayout.iconScale(at: end))
    }

    // MARK: - Size

    @Test("The button goes from 68 to 44 pt")
    func heightGoesFromLargeToSmall() {
        #expect(ProfileActionLayout.height(at: 0) == 68)
        #expect(ProfileActionLayout.height(at: 0.5) == 56)
        #expect(ProfileActionLayout.height(at: 1) == 44)
    }

    @Test("The icon goes from its size to 80 % of it")
    func iconGoesSmaller() {
        #expect(ProfileActionLayout.iconScale(at: 0) == 1)
        #expect(Self.isClose(ProfileActionLayout.iconScale(at: 1), to: 0.8))
    }
}
