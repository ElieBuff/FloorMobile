//
//  SeeAllRow.swift
//  FloorMobile
//

import SwiftUI

/// The last row of a profile section's card, which leads to the whole list:
/// "All 15 notes", "All 10 transactions", a chevron on the right, as the
/// mockup draws it. Nothing opens yet: the full lists come with their own
/// screens.
struct SeeAllRow: View {
    /// What the row says: "All 15 notes".
    let title: String

    var body: some View {
        Button {} label: {
            HStack {
                Text(title)
                Spacer()
                Image(systemName: "chevron.right")
                    .accessibilityHidden(true)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color(.Base.ink))
            .frame(minHeight: 48)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
