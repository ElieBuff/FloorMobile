//
//  TransactionItemRow.swift
//  FloorMobile
//

import SwiftUI

/// A line of an unfolded transaction (`TransactionRow`): its picture, its
/// name — "×2" after it for more than one —, its variant's traits, and what
/// was paid for it, when the source said.
struct TransactionItemRow: View {
    let item: ClientTransactions.TransactionItem

    var body: some View {
        HStack(spacing: 12) {
            ProductThumbnail(url: item.imageURL, size: 44, cornerRadius: 11)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.quantity > 1 ? "\(item.productName) ×\(item.quantity)" : item.productName)
                    .font(.subheadline)
                    .foregroundStyle(Color(.Base.ink))
                if !item.spec.isEmpty {
                    Text(item.spec.map(\.value).joined(separator: " · "))
                        .appFont(.rowDetail)
                        .foregroundStyle(Color(.OnSurface.textSecondary))
                }
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let price = item.price {
                Text(price.formattedPrice(currency: item.currency))
                    .font(.subheadline)
                    .foregroundStyle(Color(.Base.ink))
            }
        }
        .padding(.vertical, 8)
    }
}
