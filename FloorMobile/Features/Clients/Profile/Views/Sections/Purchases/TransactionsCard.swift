//
//  TransactionsCard.swift
//  FloorMobile
//

import SwiftUI

/// "Purchases" on its Transactions side (`PurchasesSection`): the three
/// latest transactions, one card, each one folded (`TransactionRow`), then
/// "All N transactions" when the client has more. The row does nothing yet.
struct TransactionsCard: View {
    let transactions: ClientTransactions

    var body: some View {
        VStack(spacing: 0) {
            ForEach(displayedTransactions) { transaction in
                TransactionRow(transaction: transaction)
                if transaction.id != displayedTransactions.last?.id || hasMoreTransactions {
                    CardDivider(inset: 0)
                }
            }
            if hasMoreTransactions {
                SeeAllRow(title: String(localized: "All \(transactions.total) transactions"))
            }
        }
        // The mockup's margins inside the card.
        .padding(.horizontal, AppSpacing.cardInset)
        .padding(.top, 4)
        .cardStyle()
    }

    /// The three latest transactions.
    private var displayedTransactions: [ClientTransactions.Transaction] {
        Array(transactions.items.prefix(3))
    }

    /// Whether the client has more transactions than the card displays.
    private var hasMoreTransactions: Bool {
        transactions.total > displayedTransactions.count
    }
}
