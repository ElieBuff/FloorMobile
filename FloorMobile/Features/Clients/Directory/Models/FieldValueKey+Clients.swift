//
//  FieldValueKey+Clients.swift
//  FloorMobile
//

import Foundation

/// The value keys the clients' screens read: the values the brand styles,
/// served by `GET setup` beside the vocabulary (`clientConfiguration`), each
/// with its tag's colours.
nonisolated extension FieldValue.Key {
    /// The brand's segments, in its order: a client's `segment` names one.
    static let clientSegment = Self(entityName: "client", field: "segment")
    /// The statuses the brand shows (`new`, `recent`, `awaitingReply`): a
    /// client's `statuses` name them.
    static let clientStatus = Self(entityName: "client", field: "status")
}
