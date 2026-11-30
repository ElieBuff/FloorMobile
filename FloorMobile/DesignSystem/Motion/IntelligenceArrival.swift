//
//  IntelligenceArrival.swift
//  FloorMobile
//

import SwiftUI

/// How the capsule of a tag Tolby's intelligence wrote comes in, as the
/// mockup plays it (canvas « Tolby - App », `paCap`): from 90 % of its size
/// and out of sight to itself, in 0.28 s, `delay` after it appears — what
/// Tolby understood of a sentence ("Your description"), the preferences it
/// worked out (a client's profile). At rest from the start under Reduce
/// Motion.
///
/// The capsule only: its words come in by `.intelligenceReveal(delay:)`, on
/// the same delay, set on the text before the tag is dressed.
///
/// ```swift
/// Text(filter.label)
///     .intelligenceReveal(delay: delay)
///     .tagStyle(.large, background: Color(.OnSurface.surfaceFaint), foreground: Color(.Pebble.deep))
///     .intelligenceArrival(delay: delay)
/// ```
struct IntelligenceArrival: ViewModifier {
    /// How long after the capsule appears it comes in: several come one
    /// after the other.
    var delay: TimeInterval = 0

    /// Whether the capsule has come on screen: set once, as it appears.
    @State private var hasArrived = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The mockup's: the scale it grows from, and how long it takes.
    private static let startScale = 0.9
    private static let duration: TimeInterval = 0.28

    func body(content: Content) -> some View {
        let isSettled = hasArrived || reduceMotion
        content
            .scaleEffect(isSettled ? 1 : Self.startScale)
            .opacity(isSettled ? 1 : 0)
            .animation(
                .timingCurve(0.2, 0.8, 0.2, 1, duration: Self.duration).delay(delay),
                value: hasArrived
            )
            .onAppear { hasArrived = true }
    }
}

extension View {
    /// Brings this capsule in as a tag Tolby's intelligence wrote
    /// (`IntelligenceArrival`): it grows into view, `delay` after it appears.
    func intelligenceArrival(delay: TimeInterval = 0) -> some View {
        modifier(IntelligenceArrival(delay: delay))
    }
}

// MARK: - Previews

#Preview("One after the other") {
    HStack(spacing: 8) {
        ForEach(Array(["Trench coats", "Outerwear"].enumerated()), id: \.offset) { index, label in
            let delay = 0.22 * Double(index)
            Text(verbatim: label)
                .intelligenceReveal(delay: delay)
                .tagStyle(.large, background: Color(.OnSurface.surfaceFaint), foreground: Color(.Pebble.deep))
                .intelligenceArrival(delay: delay)
        }
    }
    .padding()
}
