//
//  PurchasesSection.swift
//  FloorMobile
//

import SwiftUI

/// The two ways the section shows what the client bought.
private enum PurchasesView {
    case transactions
    case wardrobe
}

/// What the client bought, on their profile, as the mockup draws it
/// ("Client — Profile, complete", "Purchases"): how many pieces and what they
/// spent in all, then iOS's segmented control — as "Wished for" — between
/// two cards, in this folder: the latest transactions (`TransactionsCard`)
/// and the latest pieces (`WardrobeCard`).
///
/// Without a transaction, the section shows nothing.
struct PurchasesSection: View {
    let transactions: ClientTransactions

    /// The card shown, the transactions first.
    @State private var chosen = PurchasesView.transactions

    var body: some View {
        // Nothing without a transaction.
        if !transactions.items.isEmpty {
            content
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            ProfileSectionHeader(title: String(localized: "Purchases")) {
                Text([
                    String(inflecting: "^[\(transactions.totalUnits) piece](inflect: true)"),
                    transactions.totalSpent.formattedPrice(currency: "EUR"),
                ].joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(Color(.OnSurface.textSecondary))
            }

            Picker(String(localized: "Purchases"), selection: $chosen) {
                Text("Transactions").tag(PurchasesView.transactions)
                Text("Wardrobe").tag(PurchasesView.wardrobe)
            }
            .pickerStyle(.segmented)
            // iOS's large size, as "Wished for".
            .controlSize(.large)
            .padding(.bottom, 10)

            switch chosen {
            case .transactions: TransactionsCard(transactions: transactions)
            case .wardrobe: WardrobeCard(transactions: transactions)
            }
        }
    }
}

// MARK: - Previews

private func previewItem(_ name: String, _ color: String, _ price: Decimal, quantity: Int = 1)
    -> ClientTransactions.TransactionItem {
    .init(
        quantity: quantity, price: price, currency: "EUR", productId: name, variantId: nil, productName: name,
        imageURL: nil, spec: [ProductSpec(key: "color", value: color), ProductSpec(key: "size", value: "M")]
    )
}

private let previewTransactions = ClientTransactions(
    items: [
        .init(
            id: "t1", date: .now.addingTimeInterval(-11 * 86_400), status: "PAID", amount: 199, currency: "EUR",
            items: [previewItem("DOUDOUNE AVYNA", "navy", 199)], storeName: "Floor Paris", salesAssociateName: "Elie Buff"
        ),
        .init(
            id: "t2", date: .now.addingTimeInterval(-80 * 86_400), status: "PAID", amount: 193, currency: "EUR",
            items: [
                previewItem("ROBE CARMEN", "Tricolor Navy", 95),
                previewItem("T-SHIRT CABESTAN", "Navy White", 98, quantity: 2),
            ],
            storeName: "Floor Paris", salesAssociateName: "Elie Buff"
        ),
        .init(
            id: "t3", date: .now.addingTimeInterval(-200 * 86_400), status: "PAID", amount: 476, currency: "EUR",
            items: [
                previewItem("VESTE PEARL", "Navy White", 149), previewItem("PULL PLANCTON", "Navy", 109),
                previewItem("POLAIRE ALARIC", "navy", 79), previewItem("CIRÉ BRITANNY", "yellow", 139),
            ],
            storeName: nil, salesAssociateName: "Elie Buff"
        ),
        .init(
            id: "t4", date: .now.addingTimeInterval(-400 * 86_400), status: "PAID", amount: 220, currency: "EUR",
            items: [previewItem("Lampe de table ALBA", "sand", 220)], storeName: "Floor Paris", salesAssociateName: nil
        ),
    ],
    total: 10, totalUnits: 14, totalSpent: 2145.9
)

#Preview("Purchases") {
    ScrollView {
        PurchasesSection(transactions: previewTransactions)
            .padding(.horizontal, AppSpacing.screenInset)
    }
    .ambientBackground()
}
