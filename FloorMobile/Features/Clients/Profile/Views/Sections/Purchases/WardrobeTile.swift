//
//  WardrobeTile.swift
//  FloorMobile
//

import SwiftUI

/// One of the wardrobe's two large pieces (`WardrobeCard`): its picture, a
/// little taller than wide, its name, and its first trait with the month it
/// was bought — "navy · Nov 2026".
struct WardrobeTile: View {
    let item: ClientTransactions.TransactionItem
    /// The day of the transaction it was bought in.
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ProductThumbnail(url: item.imageURL, size: nil, aspectRatio: 1 / 1.06, cornerRadius: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.productName)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(.Base.ink))
                Text(([item.spec.first?.value].compactMap(\.self)
                    + [date.formatted(.dateTime.month(.abbreviated).year())])
                    .joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(Color(.OnSurface.textSecondary))
            }
            .lineLimit(1)
        }
    }
}
