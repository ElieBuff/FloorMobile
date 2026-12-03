//
//  IntelligenceWorking.swift
//  FloorMobile
//

import SwiftUI

/// What says that Tolby's intelligence is at work, while its answer is on
/// its way — wherever the app waits on it: "Your description", reading a
/// sentence (`ClientFiltersDescriptionSheet`), and a client's summary, up to
/// 40 s (`ProfileSummarySection`). As the mockup plays it (`C-Voix-Charge`):
/// - words in Tolby's deep violet and their three dots lighting up in turn
///   (`IntelligenceWorkingText`);
/// - shapes where the answer will be, pale violet, each crossed in a loop by
///   the reflection a text Tolby wrote comes in under
///   (`IntelligenceReveal.loopingReflection`).
///
/// Read off absolute time and stopped — the dots lit, the shapes pale —
/// under Reduce Motion and in the background, as the app's other ambient
/// motions (`SpecularSweep`).
///
/// ```swift
/// IntelligenceLabel {
///     IntelligenceWorkingText(String(localized: "Tolby is working it out"))
/// }
/// Capsule()
///     .fill(IntelligenceReveal.loopingReflection(ofShape: 0, at: context.date, paused: isMotionPaused))
/// ```
struct IntelligenceWorkingText: View {
    /// The words, without their dots.
    let words: String

    init(_ words: String) {
        self.words = words
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    /// The dots, the mockup's: each lights up every `dotsPeriod`, `dotsDelay`
    /// after the one before.
    private static let dotsPeriod: TimeInterval = 1.2
    private static let dotsDelay: TimeInterval = 0.2

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: isMotionPaused)) { context in
            Text(text(at: context.date))
        }
    }

    /// Whether the dots rest: when motion would be unwelcome (Reduce Motion)
    /// or unseen (app in the background).
    private var isMotionPaused: Bool {
        reduceMotion || scenePhase != .active
    }

    /// The words and their three dots at `date`, in one text, as the mockup
    /// writes them: three full stops in the words' own font, so they sit on
    /// the baseline, as far apart as the font sets them. Not the `ellipsis`
    /// symbol a language's download wears (`LanguageDownloadView`): its dots
    /// sit at mid-height, closer together. Each dot in its own opacity
    /// (`dotOpacity`); at rest all three are lit.
    private func text(at date: Date) -> AttributedString {
        var text = AttributedString(words)
        text.foregroundColor = Color(.Pebble.deep)
        for index in 0..<3 {
            var dot = AttributedString(".")
            dot.foregroundColor = Color(.Pebble.deep)
                .opacity(isMotionPaused ? 1 : Self.dotOpacity(index, at: date))
            text += dot
        }
        return text
    }

    /// How lit the dot `index` is at `date`, the mockup's loop: faint for the
    /// first fifth, up to full by the half, back to faint by the end, eased
    /// in and out — each dot `dotsDelay` after the one before.
    private static func dotOpacity(_ index: Int, at date: Date) -> Double {
        let elapsed = date.timeIntervalSinceReferenceDate - dotsDelay * Double(index)
        let progress = elapsed.truncatingRemainder(dividingBy: dotsPeriod) / dotsPeriod
        switch progress {
        case ..<0.2: return 0.2
        case ..<0.5: return 0.2 + 0.8 * eased((progress - 0.2) / 0.3)
        default: return 1 - 0.8 * eased((progress - 0.5) / 0.5)
        }
    }

    /// `linear`, from 0 to 1, eased in and out.
    private static func eased(_ linear: Double) -> Double {
        (1 - cos(linear * .pi)) / 2
    }
}

extension IntelligenceReveal {
    /// The reflection's loop over shapes waiting for Tolby's answer, the
    /// mockup's: it crosses each shape every `loopPeriod`, a shape
    /// `loopDelay` after the one before.
    private static let loopPeriod: TimeInterval = 1.2
    private static let loopDelay: TimeInterval = 0.15

    /// What fills the waiting shape `index` at `date`: the reflection a text
    /// Tolby wrote comes in under (`reflection`), crossing the shape once
    /// every `loopPeriod` — its geometry leaves the shape pale for almost
    /// half the loop. `paused`, it stays before the shape's edge: pale all
    /// over.
    ///
    /// `Pebble.mid` at 12 % and at 40 %: on a light ground, what the mockup's
    /// two violets give (`#5B3DF5` at 12 %, `#8E78FA` at 50 %), without a
    /// colour of their own. Decision of 17/11, on screen: one reflection as
    /// wide as the whole skeleton, laid over the pale, lit each pill whole,
    /// and far more violet than the mockup.
    static func loopingReflection(ofShape index: Int, at date: Date, paused: Bool) -> LinearGradient {
        var progress = 0.0
        if !paused {
            let elapsed = date.timeIntervalSinceReferenceDate - loopDelay * Double(index)
            progress = elapsed.truncatingRemainder(dividingBy: loopPeriod) / loopPeriod
        }
        return reflection(at: progress, pale: 0.12, bright: 0.4)
    }
}

// MARK: - Previews

#Preview("Working") {
    VStack(alignment: .leading, spacing: 12) {
        IntelligenceLabel {
            IntelligenceWorkingText("Tolby is working it out")
        }
        TimelineView(.animation) { context in
            HStack(spacing: 8) {
                ForEach(0..<2, id: \.self) { index in
                    Capsule()
                        .fill(IntelligenceReveal.loopingReflection(ofShape: index, at: context.date, paused: false))
                        .frame(width: 120, height: 34)
                }
            }
        }
    }
    .padding()
}
