//
//  ClientTransactionsDTO.swift
//  FloorMobile
//

import Foundation

/// DTO of `ClientTransactions`: the `transactions` of `client/{id}`, in the
/// BFF's `clientTransactionsSchema` — "View all" (`client/{id}/transactions`)
/// will answer in the same shape. Each transaction is a timeline line of
/// type `transaction` (`ClientTimelineDTO`), with what was bought, its store
/// and its associate beside it. Read-only.
nonisolated enum ClientTransactionsDTO {
    struct Response: Decodable, Sendable {
        var items: [Transaction]
        var total: Int
        var totalUnits: Int
        /// Always in euros.
        var totalSpent: Amount
    }

    /// One transaction. Its `type` and its `title` — the names of what was
    /// bought, joined — are not read: its lines say it.
    struct Transaction: Decodable, Sendable {
        var id: String
        var date: Date
        var status: String?
        /// The timeline's subtitle, which holds the transaction's amount.
        var subtitle: [ClientTimelineDTO.Part]
        var items: [TransactionItem]
        var store: StoreSnapshotDTO?
        var salesAssociate: SalesAssociateSnapshotDTO?
    }

    /// One line of a transaction.
    struct TransactionItem: Decodable, Sendable {
        var quantity: Int
        var price: Amount?
        var product: Product
    }

    /// An amount and its ISO 4217 code, as the source gives it.
    struct Amount: Decodable, Sendable {
        var amount: Decimal
        var currency: String?
    }

    /// The product bought.
    struct Product: Decodable, Sendable {
        var productId: String
        var variantId: String?
        var productName: String
        var imageUrl: String?
        var spec: [Spec]
    }

    /// One trait of the variant: `color` / `navy`.
    struct Spec: Decodable, Sendable {
        var key: String
        var value: String
    }
}

nonisolated extension ClientTransactions {
    /// The transactions in the server's order, the latest first, and the
    /// client's totals.
    init(dto: ClientTransactionsDTO.Response) {
        self.init(
            items: dto.items.map(Transaction.init(dto:)),
            total: dto.total,
            totalUnits: dto.totalUnits,
            totalSpent: dto.totalSpent.amount
        )
    }
}

nonisolated extension ClientTransactions.Transaction {
    /// The amount read off the subtitle's `amount` part; the store and the
    /// associate flattened into display names.
    init(dto: ClientTransactionsDTO.Transaction) {
        let amount = dto.subtitle.first { $0.type == "amount" }
        self.init(
            id: dto.id,
            date: dto.date,
            status: dto.status,
            amount: amount?.amount,
            currency: amount?.currency,
            items: dto.items.map(ClientTransactions.TransactionItem.init(dto:)),
            storeName: dto.store?.name,
            salesAssociateName: dto.salesAssociate.flatMap {
                PersonName.display(first: $0.firstName, last: $0.lastName)
            }
        )
    }
}

nonisolated extension ClientTransactions.TransactionItem {
    init(dto: ClientTransactionsDTO.TransactionItem) {
        self.init(
            quantity: dto.quantity,
            price: dto.price?.amount,
            currency: dto.price?.currency,
            productId: dto.product.productId,
            variantId: dto.product.variantId,
            productName: dto.product.productName,
            imageURL: dto.product.imageUrl.flatMap(URL.init(string:)),
            spec: dto.product.spec.map { ProductSpec(key: $0.key, value: $0.value) }
        )
    }
}
