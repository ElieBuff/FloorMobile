//
//  ClientTransactions.swift
//  FloorMobile
//

import Foundation

/// One client's transactions, as their profile carries them: the most recent
/// — 10 at most, the latest first —, each with what was bought, and what the
/// client bought in all, over every transaction. `client/{id}` sends them
/// beside the card, in the same answer (`ClientProfile.Details.transactions`);
/// a plain value, never stored.
///
/// The totals are the server's lifetime metrics, computed a few seconds
/// behind a new transaction: 0 before they are first computed, though
/// `items` may already hold transactions.
nonisolated struct ClientTransactions: Sendable, Equatable {
    /// The most recent, the latest first: not all of them (`total`).
    let items: [Transaction]
    /// How many transactions the client has in all, whatever their status.
    let total: Int
    /// How many pieces they bought in all, each line's quantity counted,
    /// cancelled and refunded transactions included.
    let totalUnits: Int
    /// What they spent in all, in euros — every total converted —, cancelled
    /// and refunded transactions included.
    let totalSpent: Decimal

    /// A transaction: when, where, with whom, and what was bought.
    nonisolated struct Transaction: Identifiable, Sendable, Equatable {
        let id: String
        let date: Date
        /// `CANCELLED`, else its payment's status (`PAID`, `REFUNDED`…),
        /// kept as the server writes it; `nil` without one.
        let status: String?
        /// What it came to; `nil` when the source sent none.
        let amount: Decimal?
        /// The amount's ISO 4217 code, as the source gives it.
        let currency: String?
        /// What was bought, line by line, in a stable order; empty when the
        /// source sent none.
        let items: [TransactionItem]
        /// The store it was made in; `nil` without one.
        let storeName: String?
        /// The associate who made it; `nil` without one.
        let salesAssociateName: String?
    }

    /// A line of a transaction: a product, how many, at what price.
    nonisolated struct TransactionItem: Sendable, Equatable {
        let quantity: Int
        /// What was paid for the line, all its quantity, discount off; `nil`
        /// when the source sent none.
        let price: Decimal?
        /// The price's ISO 4217 code, as the source gives it.
        let currency: String?
        /// The product's id at the brand.
        let productId: String
        /// The variant bought, by its id at the brand; `nil` without one.
        let variantId: String?
        /// The product's name — the one the line carries when the catalogue
        /// holds none.
        let productName: String
        /// The variant's first image, else the product's; `nil` without one.
        let imageURL: URL?
        /// What the variant is — its colour, its size —, in the server's
        /// order.
        let spec: [ProductSpec]
    }
}
