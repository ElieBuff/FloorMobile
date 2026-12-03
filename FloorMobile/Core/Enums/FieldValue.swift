//
//  FieldValue.swift
//  FloorMobile
//

import SwiftData
import SwiftUI

/// One allowed value for an open-set field of the API's data model — the
/// vocabulary served in the `enums` block of `GET setup` (`task.reason`,
/// `event.reason`, …), and the values the brand styles, served beside it in
/// `clientConfiguration` with their tag's colours (`client.segment`,
/// `client.status`): one table for every value the server lists, whatever
/// the entity and the field (the user's decision, 30/11).
///
/// One value of one field, whichever block it comes from: hence its name,
/// `EnumValue` on `develop` until 30/11, when the segments and the statuses
/// joined it. Shipped as `FieldOption` in the first schema (`main`,
/// `eccdb89`): the values are fetched again at every launch, so the rename
/// loses no data. It does leave `FieldValue` empty right after the
/// V1 → V2 migration, and `SyncManager.hasUsableCache` wants a vocabulary: a
/// first launch offline after that update stays on the loading screen until
/// the network is back.
///
/// Stored flat, one row per value, rather than as one typed object per entity:
/// the server adds entities and fields over time, and a flat row absorbs them
/// without a schema change. What the app *displays* for a value stays local
/// (see `Reason+Presentation`); what the app *offers* comes from here.
///
/// Not `Syncable`: the mark-and-sweep token exists for data arriving in pages,
/// where deleting first would empty the store if a page failed. This payload
/// lands whole, so `SetupService` saves the complete set at once.
@Model
nonisolated final class FieldValue {
    /// `"task.reason|BIRTHDAY"`. Unique: the sync rewrites everything, but the
    /// invariant costs one attribute and rules out a duplicate should another
    /// code path ever insert the same value twice.
    @Attribute(.unique) var id: String

    /// `"task"`, `"event"`, and whatever the server adds next.
    ///
    /// Named `entityName`, not `entity`: `@Model` is backed by CoreData, and
    /// `NSManagedObject` already owns an `entity` of type `NSEntityDescription`.
    /// A stored property of that name makes SwiftData read the entity
    /// description and cast it to `String` — the process aborts on the first
    /// insert.
    var entityName: String
    var field: String
    /// The raw server value, e.g. `"BIRTHDAY"`. Kept raw, like `statusRaw`
    /// elsewhere: typing it is the presentation layer's business.
    var value: String
    /// The position the server listed it at. A picker shows the vocabulary in
    /// the order the backend chose — a product decision, not an alphabetical
    /// accident.
    var rank: Int
    /// The fill of the value's tag, `#RRGGBB` or `#RRGGBBAA` (its opacity
    /// last), raw as the server sends it, for a value the brand styles — a
    /// client's segment or status; `nil` for a plain vocabulary, and while
    /// the console has not saved the value's colours.
    var backgroundColorHex: String?
    /// The tag's text colour, in the same form; `nil` likewise.
    var textColorHex: String?

    init(
        entityName: String, field: String, value: String, rank: Int,
        backgroundColorHex: String? = nil, textColorHex: String? = nil
    ) {
        self.id = Self.identifier(entityName: entityName, field: field, value: value)
        self.entityName = entityName
        self.field = field
        self.value = value
        self.rank = rank
        self.backgroundColorHex = backgroundColorHex
        self.textColorHex = textColorHex
    }
}

nonisolated extension FieldValue {
    static func identifier(entityName: String, field: String, value: String) -> String {
        "\(entityName).\(field)|\(value)"
    }

    /// The id of `key`'s value `value` — to fetch only the rows a screen
    /// shows: `"client.status|recent"`.
    static func identifier(for key: Key, value: String) -> String {
        identifier(entityName: key.entityName, field: key.field, value: value)
    }

    /// Names an (entity, field) pair of the server's vocabulary. Declared
    /// here, but the constants belong to whoever reads them: each feature adds
    /// its own in an extension, so `Core` never learns feature names.
    struct Key: Sendable, Equatable {
        let entityName: String
        let field: String
    }

    /// `key`'s allowed values, in the server's own order — ready for `@Query`.
    /// The two locals are not decoration: `#Predicate` cannot capture a
    /// property of an outer value, only plain variables.
    static func descriptor(for key: Key) -> FetchDescriptor<FieldValue> {
        let entityName = key.entityName
        let field = key.field
        return FetchDescriptor<FieldValue>(
            predicate: #Predicate { $0.entityName == entityName && $0.field == field },
            sortBy: [SortDescriptor(\.rank, order: .forward)]
        )
    }

    // MARK: - Lookup

    /// The value among `values` that `code` names, or `nil` — for no code,
    /// and for one the brand does not list. The same code, case included, as
    /// the server writes it on a record and in a filter's values: a client's
    /// row and a filter's pill name the same segment.
    static func named(_ code: String?, in values: [FieldValue]) -> FieldValue? {
        guard let code else { return nil }
        return values.first { $0.value == code }
    }
}

nonisolated extension FieldValue {

    // MARK: - Display

    /// The value's two colours as the server sends them, read; `nil` when
    /// either one is missing or does not read. One pair for light and dark
    /// alike.
    private var resolvedColors: (background: Color.Resolved, text: Color.Resolved)? {
        guard let backgroundHex = backgroundColorHex,
              let background = Color.Resolved(hex: backgroundHex),
              let textHex = textColorHex,
              let text = Color.Resolved(hex: textHex)
        else { return nil }
        return (background, text)
    }

    /// The tag's fill and text colours, or `nil` when either one is missing
    /// or does not read: what to do then is the reader's — no tag for a
    /// segment (decision of 15/11), the app's default badge for a status.
    var tagColors: (background: Color, foreground: Color)? {
        resolvedColors.map { (Color($0.background), Color($0.text)) }
    }

    /// The colours of a segment's dot in "Sort & filter"
    /// (`ClientSortFilterView`), drawn from the tag's (decision of 18/11):
    /// its fill is the tag's background 2.5 times as opaque, up to opaque —
    /// the mockup's dots against its tags (25, 55 and 100 % for 10, 24 and
    /// 100 %) —, its ring the tag's text colour at 35 %, a soft edge rather
    /// than a dark circle around a pale centre. `nil` as `tagColors` is: no
    /// dot for a segment without its colours.
    var dotColors: (fill: Color, ring: Color)? {
        guard var (fill, ring) = resolvedColors else { return nil }
        fill.opacity = min(1, fill.opacity * 2.5)
        ring.opacity *= 0.35
        return (Color(fill), Color(ring))
    }
}
