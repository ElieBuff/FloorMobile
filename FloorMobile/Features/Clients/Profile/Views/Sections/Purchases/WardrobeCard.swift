//
//  WardrobeCard.swift
//  FloorMobile
//

import SwiftUI

/// "Purchases" on its Wardrobe side (`PurchasesSection`): the ten latest
/// pieces, one card — the first two large (`WardrobeTile`), the other eight
/// small, the picture alone —, then "All N pieces" when the client bought
/// more. The row does nothing yet.
struct WardrobeCard: View {
    let transactions: ClientTransactions

    var body: some View {
        VStack(spacing: 0) {
            // The first two pieces large, two columns.
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2), spacing: 10) {
                ForEach(Array(wardrobeItems.prefix(2).enumerated()), id: \.offset) { _, piece in
                    WardrobeTile(item: piece.item, date: piece.date)
                }
            }
            // The others small, four columns.
            if wardrobeItems.count > 2 {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(Array(wardrobeItems.dropFirst(2).enumerated()), id: \.offset) { _, piece in
                        ProductThumbnail(
                            url: piece.item.imageURL, size: nil, cornerRadius: 14, label: piece.item.productName
                        )
                    }
                }
                .padding(.top, 10)
            }
            if hasMorePieces {
                CardDivider(inset: 0)
                    .padding(.top, 14)
                SeeAllRow(title: String(localized: "All \(transactions.totalUnits) pieces"))
            }
        }
        // The mockup's margins inside the card.
        .padding(.horizontal, AppSpacing.cardInset)
        .padding(.top, AppSpacing.cardInset)
        .padding(.bottom, hasMorePieces ? 0 : AppSpacing.cardInset)
        .cardStyle()
    }

    /// The ten latest pieces, each with its transaction's day.
    private var wardrobeItems: [(item: ClientTransactions.TransactionItem, date: Date)] {
        Array(transactions.items.flatMap { transaction in
            transaction.items.map { (item: $0, date: transaction.date) }
        }.prefix(10))
    }

    /// Whether the client bought more pieces than the card displays.
    private var hasMorePieces: Bool {
        transactions.totalUnits > wardrobeItems.count
    }
}
