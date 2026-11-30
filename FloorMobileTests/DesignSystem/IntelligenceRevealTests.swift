//
//  IntelligenceRevealTests.swift
//  FloorMobileTests
//

import CoreGraphics
import Testing
@testable import FloorMobile

/// The bars of a text Tolby's intelligence wrote (`IntelligenceReveal`):
/// where each stands along the reveal, how visible it is, how many a
/// paragraph gets and how wide they are. The drawing itself is checked on
/// screen.
@Suite("Intelligence reveal")
struct IntelligenceRevealTests {

    // MARK: - A bar's crossing

    @Test("A line's bar goes from rest to crossed in its 0.75 s, and stays crossed after")
    func lineBarProgress() {
        #expect(IntelligenceReveal.barProgress(0, at: 0, in: .line) == 0)
        #expect(IntelligenceReveal.barProgress(0, at: 0.375, in: .line) == 0.5)
        #expect(IntelligenceReveal.barProgress(0, at: 0.75, in: .line) == 1)
        #expect(IntelligenceReveal.barProgress(0, at: 2, in: .line) == 1)
    }

    @Test("A paragraph's bars start one after the other, each waiting at rest until its turn")
    func paragraphBarsAreStaggered() {
        // 0.08 s in: the first is on its way, the second starts, the third waits.
        #expect(abs(IntelligenceReveal.barProgress(0, at: 0.08, in: .paragraph) - 0.08) < 1e-9)
        #expect(IntelligenceReveal.barProgress(1, at: 0.08, in: .paragraph) == 0)
        #expect(IntelligenceReveal.barProgress(2, at: 0.08, in: .paragraph) == 0)

        // Each is crossed its second later; the last, at the bars' end.
        #expect(IntelligenceReveal.barProgress(0, at: 1, in: .paragraph) == 1)
        #expect(abs(IntelligenceReveal.barProgress(1, at: 1, in: .paragraph) - 0.92) < 1e-9)
        // Within a hair: 1.16 − 0.16 is 0.9999999999999999 in floating point.
        #expect(
            abs(IntelligenceReveal.barProgress(2, at: IntelligenceReveal.Form.paragraph.barsEnd, in: .paragraph) - 1)
                < 1e-9
        )
    }

    @Test("A line has one bar and no stagger: its bars end with its crossing")
    func lineHasOneBar() {
        #expect(IntelligenceReveal.Form.line.maxBars == 1)
        #expect(IntelligenceReveal.Form.line.barsEnd == 0.75)
        #expect(abs(IntelligenceReveal.Form.paragraph.barsEnd - 1.16) < 1e-9)
    }

    @Test("A line's bars start as it appears, a paragraph's 0.3 s after")
    func startDelay() {
        #expect(IntelligenceReveal.Form.line.startDelay == 0)
        #expect(IntelligenceReveal.Form.paragraph.startDelay == 0.3)
    }

    // MARK: - A bar's fade

    @Test("A bar is whole until 78 % of its crossing, then fades, gone at its end")
    func barOpacity() {
        #expect(IntelligenceReveal.barOpacity(at: 0) == 1)
        #expect(IntelligenceReveal.barOpacity(at: 0.5) == 1)
        #expect(IntelligenceReveal.barOpacity(at: 0.78) == 1)
        #expect(abs(IntelligenceReveal.barOpacity(at: 0.89) - 0.5) < 1e-9)
        #expect(abs(IntelligenceReveal.barOpacity(at: 1)) < 1e-9)
    }

    // MARK: - A paragraph's bars

    @Test("A paragraph gets a bar a line, three at most, one at least", arguments: [
        (CGFloat(21), 1), (42, 2), (63, 3), (126, 3), (0, 1),
    ])
    func barCount(height: CGFloat, expected: Int) {
        #expect(IntelligenceReveal.barCount(forHeight: height, linePitch: 21) == expected)
    }

    @Test("A paragraph's first bar is as wide as the text, the second 22 pt short, the third at 54 %")
    func paragraphBarWidths() {
        #expect(IntelligenceReveal.paragraphBarWidth(0, in: 300) == 300)
        #expect(IntelligenceReveal.paragraphBarWidth(1, in: 300) == 278)
        #expect(IntelligenceReveal.paragraphBarWidth(2, in: 300) == 162)
        // A text narrower than the inset: no negative width.
        #expect(IntelligenceReveal.paragraphBarWidth(1, in: 10) == 0)
    }
}
