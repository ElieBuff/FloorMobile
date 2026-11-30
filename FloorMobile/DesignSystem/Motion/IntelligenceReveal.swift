//
//  IntelligenceReveal.swift
//  FloorMobile
//

import SwiftUI

/// How a text Tolby's intelligence wrote comes on screen, once, as it
/// appears — wherever the app shows one (decision of 18/11): what Tolby
/// understood of a sentence ("Your description"), a client's summary and the
/// preferences Tolby worked out (their profile). As the mockups play it
/// (canvas « Tolby - App »), in two forms (`Form`):
/// - `.line`, a text on one line, in a tag (`C-Voix-Compris`, `paSkel` then
///   `paTxt`): a violet bar as wide as the text, 8 pt high, crossed by a
///   reflection in 0.75 s, and gone over its last 22 %; 0.68 s in, the text
///   itself, in 0.65 s: out of a 5 pt blur and into view over the first
///   55 %, from a pale violet through Tolby's middle one to its deep one.
/// - `.paragraph`, a text on several lines (`Main`, `paSkl` then `paSum`):
///   a bar where each of its lines will be, three at most, the third
///   shorter; 0.3 s after the text appears they start, each 0.08 s after
///   the one above and crossed in 1 s; 0.95 s in, the text, in 0.8 s, from
///   the pale violet through the middle one to the ink.
///
/// It sets the text's colour, once revealed: Tolby's deep violet for a line —
/// what the intelligence wrote reads as such —, the ink for a paragraph,
/// which would not read in violet. Under Reduce Motion the text shows at
/// once, in that colour.
///
/// A paragraph's bars stand at the line height of iOS's `.callout`, the
/// style the one paragraph revealed is written in (a client's summary): a
/// sketch of the lines to come, not a measure of them.
///
/// Played by SwiftUI's `KeyframeAnimator`, several properties along one
/// timeline — not `TimelineView` off absolute time, which the app's loops
/// take (`SpecularSweep`): this plays once. The view rather than the
/// `keyframeAnimator` modifier, whose content closure is `@Sendable` and so
/// off the main actor.
///
/// ```swift
/// Text(filter.label)
///     .intelligenceReveal(delay: 0.22 * Double(index))
/// Text(summary)
///     .intelligenceReveal(.paragraph)
/// ```
struct IntelligenceReveal: ViewModifier {
    /// What is revealed, each with the mockup's own timing.
    nonisolated enum Form: Sendable {
        /// A text on one line: one bar, the text left in Tolby's deep violet.
        case line
        /// A text on several lines: a bar a line, three at most, the text
        /// left in the ink.
        case paragraph

        /// How long after the text appears its bars start, the mockup's: at
        /// once for a line, 0.3 s for a paragraph — before any `delay` the
        /// caller adds.
        var startDelay: TimeInterval {
            switch self {
            case .line: 0
            case .paragraph: 0.3
            }
        }

        /// The most bars it draws.
        var maxBars: Int {
            switch self {
            case .line: 1
            case .paragraph: 3
            }
        }

        /// How long the reflection takes to cross a bar.
        var barDuration: TimeInterval {
            switch self {
            case .line: 0.75
            case .paragraph: 1
            }
        }

        /// How long after the bar above a bar starts.
        var barStagger: TimeInterval {
            switch self {
            case .line: 0
            case .paragraph: 0.08
            }
        }

        /// When the last bar is gone, from the reveal's start.
        var barsEnd: TimeInterval {
            barDuration + barStagger * Double(maxBars - 1)
        }

        /// When the text starts, from the reveal's start.
        var textDelay: TimeInterval {
            switch self {
            case .line: 0.68
            case .paragraph: 0.95
            }
        }

        /// How long the text takes.
        var textDuration: TimeInterval {
            switch self {
            case .line: 0.65
            case .paragraph: 0.8
            }
        }

        /// The share of `textDuration` the text takes to come into view.
        var textClearShare: Double {
            switch self {
            case .line: 0.55
            case .paragraph: 0.45
            }
        }
    }

    var form: Form = .line
    /// How much longer than its form's own start (`Form.startDelay`) the
    /// reveal waits: several texts come one after the other.
    var delay: TimeInterval = 0

    /// Whether the reveal has started — its form's start and `delay` after
    /// the text appeared: it plays the keyframes. Until then the text stays
    /// hidden and its bars wait at rest, as the mockup holds them.
    @State private var hasStarted = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// From one line of a paragraph to the next: `.callout`'s, at the
    /// reader's text size.
    @ScaledMetric(relativeTo: .callout) private var linePitch: CGFloat = 21

    /// A bar, the mockup's: its height, and the share of its crossing after
    /// which it fades.
    private static let barHeight: CGFloat = 8
    private nonisolated static let barFadeStart = 0.78
    /// `Pebble.mid` at 16 % and at 60 %: the mockup's `#5B3DF5` at 16 % and
    /// `#8E78FA` at 75 %, lowered as the skeleton's was on screen (17/11,
    /// `ClientFiltersDescriptionSheet`).
    private static let barPale = 0.16
    private static let barBright = 0.6
    /// A paragraph's bars, the mockup's: the second 22 pt short of the
    /// text's width, the third at 54 % of it.
    private nonisolated static let secondBarInset: CGFloat = 22
    private nonisolated static let thirdBarShare: CGFloat = 0.54
    /// The blur the text comes out of.
    private static let blurRadius: CGFloat = 5

    func body(content: Content) -> some View {
        if reduceMotion {
            content.foregroundStyle(settledColor)
        } else {
            KeyframeAnimator(initialValue: Reveal(elapsed: form.barsEnd), trigger: hasStarted) { reveal in
                content
                    .foregroundStyle(tint(at: reveal.tint))
                    .opacity(hasStarted ? reveal.clarity : 0)
                    .blur(radius: Self.blurRadius * (1 - reveal.clarity))
                    .overlay {
                        bars(at: hasStarted ? reveal.elapsed : 0)
                            .accessibilityHidden(true)
                    }
            } keyframes: { _ in
                KeyframeTrack(\.elapsed) {
                    MoveKeyframe(0)
                    LinearKeyframe(form.barsEnd, duration: form.barsEnd)
                }
                KeyframeTrack(\.clarity) {
                    MoveKeyframe(0)
                    LinearKeyframe(0, duration: form.textDelay)
                    LinearKeyframe(1, duration: form.textDuration * form.textClearShare, timingCurve: .easeOut)
                }
                KeyframeTrack(\.tint) {
                    MoveKeyframe(0)
                    LinearKeyframe(0, duration: form.textDelay)
                    LinearKeyframe(1, duration: form.textDuration * form.textClearShare, timingCurve: .easeOut)
                    LinearKeyframe(
                        2, duration: form.textDuration * (1 - form.textClearShare), timingCurve: .easeOut
                    )
                }
            }
            .task {
                // Cancelled when the text leaves the screen before its turn:
                // nothing to start then.
                guard (try? await Task.sleep(for: .seconds(form.startDelay + delay))) != nil else { return }
                hasStarted = true
            }
        }
    }

    // MARK: - Bars

    /// The bars `elapsed` seconds into the reveal: one across a line, at its
    /// middle; a paragraph's from its top, a line apart, as many as it has
    /// lines.
    @ViewBuilder
    private func bars(at elapsed: TimeInterval) -> some View {
        switch form {
        case .line:
            bar(0, at: elapsed)
        case .paragraph:
            GeometryReader { text in
                VStack(alignment: .leading, spacing: linePitch - Self.barHeight) {
                    ForEach(0..<Self.barCount(forHeight: text.size.height, linePitch: linePitch), id: \.self) { index in
                        bar(index, at: elapsed)
                            .frame(width: Self.paragraphBarWidth(index, in: text.size.width))
                    }
                }
                // Each bar at the middle of its line.
                .padding(.top, (linePitch - Self.barHeight) / 2)
            }
        }
    }

    /// The bar of that rank, `elapsed` seconds into the reveal.
    private func bar(_ index: Int, at elapsed: TimeInterval) -> some View {
        let progress = Self.barProgress(index, at: elapsed, in: form)
        return Capsule()
            .fill(Self.reflection(at: progress, pale: Self.barPale, bright: Self.barBright))
            .frame(height: Self.barHeight)
            .opacity(Self.barOpacity(at: progress))
    }

    /// How far the reflection is across the bar of that rank, from 0 to 1,
    /// `elapsed` seconds into the reveal: each bar starts `barStagger` after
    /// the one above, and waits at rest until then.
    nonisolated static func barProgress(_ index: Int, at elapsed: TimeInterval, in form: Form) -> Double {
        let own = (elapsed - form.barStagger * Double(index)) / form.barDuration
        return min(max(own, 0), 1)
    }

    /// How visible a bar is, `progress` across its crossing: whole until
    /// `barFadeStart`, then gone by the end.
    nonisolated static func barOpacity(at progress: Double) -> Double {
        guard progress > barFadeStart else { return 1 }
        return max(1 - (progress - barFadeStart) / (1 - barFadeStart), 0)
    }

    /// How many bars a paragraph `height` high gets: one a line, three at
    /// most, one at least.
    nonisolated static func barCount(forHeight height: CGFloat, linePitch: CGFloat) -> Int {
        guard linePitch > 0 else { return 1 }
        return min(max(Int((height / linePitch).rounded()), 1), Form.paragraph.maxBars)
    }

    /// How wide a paragraph's bar of that rank is, in a text `width` wide.
    nonisolated static func paragraphBarWidth(_ index: Int, in width: CGFloat) -> CGFloat {
        switch index {
        case 0: width
        case 1: max(width - secondBarInset, 0)
        default: width * thirdBarShare
        }
    }

    // MARK: - Colours

    /// The text's colour once revealed.
    private var settledColor: Color {
        switch form {
        case .line: Color(.Pebble.deep)
        case .paragraph: Color(.Base.ink)
        }
    }

    /// The text's colour along its reveal: `tint` 0 is Tolby's pale violet, 1
    /// its middle one, 2 the colour it is left in — for a line, the mockup's
    /// `#B9A8FF`, `#8E78FA` and `#4B2FD6`, in the pebble's own colours.
    private func tint(at tint: Double) -> Color {
        tint < 1
            ? Color(.Pebble.light).mix(with: Color(.Pebble.mid), by: tint)
            : Color(.Pebble.mid).mix(with: settledColor, by: tint - 1)
    }

    /// The reflection that crosses a shape Tolby is about to fill — this
    /// reveal's bars, and the skeleton of "Your description" while Tolby works
    /// (`ClientFiltersDescriptionSheet`) —, as the mockup draws it: one
    /// gradient 2.2 times as wide as the shape, `Pebble.mid` at `pale` but for
    /// its middle third, which rises to `bright` — the pale turns into it,
    /// nothing is laid over. At `progress` 0 its centre sits before the
    /// shape's leading edge (−0.46): pale all over, the shape at rest; at 1,
    /// past its trailing one (2.66).
    static func reflection(at progress: Double, pale: Double, bright: Double) -> LinearGradient {
        let rest = Color(.Pebble.mid).opacity(pale)
        let centre = -0.46 + 3.12 * progress
        return LinearGradient(
            stops: [
                .init(color: rest, location: 0.34),
                .init(color: Color(.Pebble.mid).opacity(bright), location: 0.5),
                .init(color: rest, location: 0.66),
            ],
            startPoint: UnitPoint(x: centre - 1.1, y: 0.5),
            endPoint: UnitPoint(x: centre + 1.1, y: 0.5)
        )
    }
}

/// Where a text stands along its reveal: what the keyframes move. At rest it
/// is the text revealed — its bars gone, `elapsed` past their end —, and the
/// keyframes start by moving away from it — so the text ends revealed
/// wherever the animator leaves its value once they are played.
private struct Reveal {
    /// The seconds since the reveal started, for the bars
    /// (`IntelligenceReveal.barProgress`).
    var elapsed: TimeInterval
    /// How far the text is into view and out of its blur, from 0 to 1.
    var clarity = 1.0
    /// The text's colour, from 0 to 2 (`IntelligenceReveal.tint(at:)`).
    var tint = 2.0
}

extension View {
    /// Brings this text in as Tolby's intelligence writes it
    /// (`IntelligenceReveal`): violet bars, then the text out of a blur —
    /// `delay` after it appears. A line is left in Tolby's violet, a
    /// paragraph in the ink.
    func intelligenceReveal(_ form: IntelligenceReveal.Form = .line, delay: TimeInterval = 0) -> some View {
        modifier(IntelligenceReveal(form: form, delay: delay))
    }
}

// MARK: - Previews

#Preview("One after the other") {
    VStack(alignment: .leading, spacing: 12) {
        ForEach(Array(["Segment · VIC", "Opted in · WhatsApp", "Bought in the last 3 months"].enumerated()),
                id: \.offset) { index, label in
            Text(verbatim: label)
                .font(.footnote.weight(.medium))
                .intelligenceReveal(delay: 0.22 * Double(index))
        }
    }
    .padding()
}

// A client's summary, then one short enough for two bars.
#Preview("A paragraph") {
    VStack(alignment: .leading, spacing: 24) {
        Text(verbatim: "Bought the Kensington trench on 2 June, 48 regular. Asked last night whether the Harrington comes in black, size 48.")
            .intelligenceReveal(.paragraph)
        Text(verbatim: "Asked last night whether the Harrington comes in black.")
            .intelligenceReveal(.paragraph)
    }
    .font(.callout)
    .padding()
}
