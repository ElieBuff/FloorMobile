//
//  CGImageLiftingSubjectTests.swift
//  FloorMobileTests
//

import CoreGraphics
import Testing
@testable import FloorMobile

/// A subject's mask laid on pictures drawn in the test (`TestPicture`): what
/// Vision's mask does once it has one. Vision itself is Apple's, not tested
/// here.
@Suite("CGImage lifting its subject")
struct CGImageLiftingSubjectTests {

    private static let white: (UInt8, UInt8, UInt8, UInt8) = (255, 255, 255, 255)
    private static let navy: (UInt8, UInt8, UInt8, UInt8) = (20, 30, 90, 255)

    /// Whether (x, y) is in the middle half of the picture: the subject.
    private static func inMiddle(_ x: Int, _ y: Int) -> Bool {
        (12..<36).contains(x) && (12..<36).contains(y)
    }

    @Test("Around the subject goes, the subject stays as it was")
    func aroundGoes() throws {
        let image = try TestPicture.make { x, y in Self.inMiddle(x, y) ? Self.navy : Self.white }

        let lifted = try #require(image.masked { x, y in Self.inMiddle(x, y) ? 1 : 0 })

        #expect(try TestPicture.pixel(of: lifted.image, x: 0, y: 0).alpha == 0)
        let subject = try TestPicture.pixel(of: lifted.image, x: 24, y: 24)
        #expect([subject.red, subject.green, subject.blue, subject.alpha] == [20, 30, 90, 255])
        #expect(!lifted.touchesEdge)
    }

    @Test("Half the mask, half see-through")
    func partialMaskIsPartlySeeThrough() throws {
        let image = try TestPicture.make { _, _ in Self.navy }

        let lifted = try #require(image.masked { _, _ in 0.5 })

        let pixel = try TestPicture.pixel(of: lifted.image, x: 24, y: 24)
        #expect((120...135).contains(pixel.alpha))
    }

    @Test("A subject the edge cuts — a model cut at the knees — touches it")
    func subjectCutByEdgeTouchesIt() throws {
        let image = try TestPicture.make { _, _ in Self.navy }

        // Down to the bottom row, across half of it.
        let lifted = try #require(image.masked { x, y in (12..<36).contains(x) && y >= 12 ? 1 : 0 })

        #expect(lifted.touchesEdge)
    }

    @Test("A sleeve's tip on the edge — under a fifth of a side — does not touch it")
    func tipOnEdgeDoesNotTouch() throws {
        let image = try TestPicture.make { _, _ in Self.navy }

        // The subject, and a tip reaching the right side over 6 of its 48 rows.
        let lifted = try #require(image.masked { x, y in
            Self.inMiddle(x, y) || (x >= 36 && (20..<26).contains(y)) ? 1 : 0
        })

        #expect(!lifted.touchesEdge)
    }
}
