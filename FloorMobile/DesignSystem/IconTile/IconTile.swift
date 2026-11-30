//
//  IconTile.swift
//  FloorMobile
//

import SwiftUI

/// A glyph on its own rounded square: 18 pt on a tile of 36 — the reason
/// that opens a task or an event row (`ReasonIcon`), the symbol of a next
/// step in a client's summary (`ProfileSummarySection`).
///
/// One size wherever it stands (the user's rule, 22/11); the glyph's colour
/// and the tile's are the caller's.
///
/// ```swift
/// IconTile(icon: Image(systemName: "bag"), tint: Color(.Base.ink), fill: Color(.Base.paper))
/// ```
struct IconTile: View {
    let icon: Image
    /// The glyph's colour.
    let tint: Color
    /// The tile's colour.
    let fill: Color

    var body: some View {
        icon
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: 18, height: 18)
            .foregroundStyle(tint)
            .frame(width: 36, height: 36)
            .background(fill, in: RoundedRectangle(cornerRadius: AppRadius.small))
    }
}

// MARK: - Previews

#Preview("A symbol on white") {
    HStack(spacing: 9) {
        IconTile(icon: Image(systemName: "bag"), tint: Color(.Base.ink), fill: Color(.Base.paper))
        IconTile(icon: Image(systemName: "bubble.left"), tint: Color(.Base.ink), fill: Color(.Base.paper))
    }
    .padding(24)
    .background(Color(.Base.canvas))
}
