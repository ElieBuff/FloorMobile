//
//  AppBorder.swift
//  FloorMobile
//

import SwiftUI

/// A hairline border, and its presets. Three today: a neutral outline that
/// separates a card from the background, the brighter, lit rim of a featured
/// card, and a dashed outline in the colour the caller gives (`dashed(_:)`).
///
/// Whatever draws it — a card (`.cardStyle(border:)`), a tag
/// (`.tagStyle(border:)`) — strokes it with `strokeStyle`, so one border looks
/// the same on both.
struct AppBorder {
    var color: Color
    var width: CGFloat = 1
    /// The lengths of its dashes and of the gaps between them, in turn, as
    /// `StrokeStyle` takes them; empty for a solid line.
    var dash: [CGFloat] = []

    /// The neutral outline separating a card from the background.
    static let neutral = AppBorder(color: Color(.OnCanvas.borderDefault))
    /// The bright, lit rim of a featured card (`.featuredCardStyle`).
    static let bright = AppBorder(color: Color(.Base.paper).opacity(0.9))

    /// A dashed outline in `color`: the mockups' 1 pt dashed border as a
    /// browser draws it, 3 pt dashes 3 pt apart. What is not there yet — a
    /// channel the client has not agreed to, a list of their profile still
    /// empty — in the ink at 45 %, by default; what Tolby did not understand,
    /// in its brown.
    static func dashed(_ color: Color = Color(.OnSurface.textTertiary)) -> AppBorder {
        AppBorder(color: color, dash: [3, 3])
    }

    /// How its line is stroked: its width, and its dashes if it has any.
    var strokeStyle: StrokeStyle {
        StrokeStyle(lineWidth: width, dash: dash)
    }
}
