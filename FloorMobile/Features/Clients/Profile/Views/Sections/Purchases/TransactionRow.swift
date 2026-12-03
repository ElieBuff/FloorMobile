//
//  TransactionRow.swift
//  FloorMobile
//

import SwiftUI

/// A transaction of "Purchases" (`TransactionsCard`), Apple's
/// `DisclosureGroup` — several can be open at once, as the mockup. Folded:
/// its day and its amount, how many pieces, where and with whom, and the
/// pictures of its lines, four at most. Unfolded: its lines instead of the
/// pictures (`TransactionItemRow`).
struct TransactionRow: View {
    let transaction: ClientTransactions.Transaction

    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(spacing: 0) {
                ForEach(Array(transaction.items.enumerated()), id: \.offset) { _, item in
                    TransactionItemRow(item: item)
                }
            }
            .padding(.bottom, 6)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(transaction.date.formatted(.dateTime.day().month(.abbreviated).year()))
                    Spacer()
                    if let amount = transaction.amount {
                        Text(amount.formattedPrice(currency: transaction.currency))
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(.Base.ink))
                Text(([String(inflecting: "^[\(pieceCount) piece](inflect: true)")]
                    + [transaction.storeName, transaction.salesAssociateName].compactMap(\.self))
                    .joined(separator: " · "))
                    .appFont(.rowDetail)
                    .foregroundStyle(Color(.OnSurface.textSecondary))
                    .lineLimit(1)
                if !isExpanded {
                    HStack(spacing: 6) {
                        ForEach(Array(transaction.items.prefix(4).enumerated()), id: \.offset) { _, item in
                            ProductThumbnail(url: item.imageURL, size: 40, cornerRadius: 10)
                        }
                    }
                    .padding(.top, 6)
                }
            }
            .padding(.vertical, 14)
        }
        .tint(Color(.OnSurface.textSecondary))
    }

    /// How many pieces it holds: its lines' quantities.
    private var pieceCount: Int {
        transaction.items.map(\.quantity).reduce(0, +)
    }
}
