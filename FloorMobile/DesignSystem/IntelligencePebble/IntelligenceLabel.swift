//
//  IntelligenceLabel.swift
//  FloorMobile
//

import SwiftUI

/// Tolby's pebble, then a few words in Tolby's violet: what names something
/// its intelligence does or wrote — "Tolby is working it out…" and "Tolby
/// understood" ("Your description"), "AI summary" and "Worked out by Tolby
/// Intelligence" (a client's profile).
///
/// One size wherever it stands (the user's rule, 22/11: the mockups' few
/// points apart do not make two components): the pebble in a box of 16,
/// 12 pt semibold words, 8 pt between them.
///
/// The words are the caller's view — a text, or one whose dots light up in
/// turn; a colour they set themselves wins over the violet.
///
/// ```swift
/// IntelligenceLabel {
///     Text("AI summary")
/// }
/// ```
struct IntelligenceLabel<Words: View>: View {
    @ViewBuilder var words: () -> Words

    var body: some View {
        HStack(spacing: 8) {
            // 12 pt drawn in a box of 16, the mockup's.
            IntelligencePebble(size: 12)
                .frame(width: 16, height: 16)
            words()
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color(.Pebble.deep))
        }
    }
}

// MARK: - Previews

#Preview("AI summary") {
    IntelligenceLabel {
        Text(verbatim: "AI summary")
    }
    .padding()
}
