//
//  ProfileIdentitySection.swift
//  FloorMobile
//

import SwiftData
import SwiftUI
import UIKit

/// Who the client is, at the top of their profile: their name, large, the
/// line of their store and advisor, then their tags — their segment and
/// each of their statuses in the brand's colours, and the brand's number for
/// them, which a touch copies. As the mockup draws it ("Fiche client —
/// Profile").
///
/// Plain content of the page (`ClientProfileView`), not the bar's large
/// title: iOS's own does not go with actions pinned under the bar (they stay
/// put while it folds, then jump — tried on iOS 27.2, 22/11). The name goes
/// from here up into the bar as the page scrolls (`ProfileHeaderName`).
///
/// As it goes, the store line and the tags fade and blur over the first
/// half of its journey (`ProfileHeaderScroll.linesFade`): the name rises
/// slower than the page, and the lines would run into it.
///
/// Measures its own height for the scroll's rules (`ProfileHeaderScroll`):
/// the scroll that brings the actions to the bar.
struct ProfileIdentitySection: View {
    /// Between the name, the store line and the tags.
    private static let spacing: CGFloat = 8
    /// Beside the text, inside the page's own inset.
    private static let sideInset: CGFloat = 4
    /// Above the name, as the mockup draws it.
    private static let topInset: CGFloat = 16
    /// Before the actions: the mockup's 14 pt, less what the actions stand
    /// down by in their own slot.
    private static let bottomInset: CGFloat = 14 - ProfileActionsSection.topInset
    /// The copy icon, as drawn.
    private static let copyIconSize: CGFloat = 16

    /// How many times the number was copied: each one is felt, the only
    /// sign a copy gives.
    @State private var copies = 0
    /// The rows of the client's segment and statuses, and only those (three
    /// at most), with their colours, as `GET setup` stored them.
    @Query private var tagValues: [FieldValue]

    let client: ClientItem
    let scroll: ProfileHeaderScroll

    init(client: ClientItem, scroll: ProfileHeaderScroll) {
        self.client = client
        self.scroll = scroll
        var ids = client.statuses.map { FieldValue.identifier(for: .clientStatus, value: $0) }
        if let segment = client.segment {
            ids.append(FieldValue.identifier(for: .clientSegment, value: segment))
        }
        _tagValues = Query(filter: #Predicate<FieldValue> { ids.contains($0.id) })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Self.spacing) {
            ProfileHeaderName(name: client.displayLabel, scroll: scroll)

            Group {
                if let storeLine {
                    Text(storeLine)
                        .font(.subheadline)
                        .foregroundStyle(Color(.OnSurface.textSecondary))
                }

                tags
            }
            .opacity(1 - scroll.linesFade)
            .blur(radius: 8 * scroll.linesFade)
            .offset(y: -5 * scroll.linesFade)
            // Gone, the number's copy button takes no touch.
            .allowsHitTesting(scroll.linesFade < 1)
        }
        .padding(.horizontal, Self.sideInset)
        .padding(.top, Self.topInset)
        .padding(.bottom, Self.bottomInset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
            scroll.measure(identityHeight: height)
        }
    }

    /// The store, then the advisor, as the mockup writes them: "Regent Street
    /// · Advisor Max Lenval"; either alone when the other is missing, no line
    /// when neither is there.
    private var storeLine: String? {
        let advisor = client.salesAssociateName.map { String(localized: "Advisor \($0)") }
        let parts = [client.storeName, advisor].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// The segment in its colours — no tag for one the console has not
    /// coloured, as in the list (`ClientRow`) —, each status, then the number
    /// when the brand has one for the client.
    private var tags: some View {
        HStack(spacing: Self.spacing) {
            if let segment = client.segment, let colors = tagColors(for: .clientSegment, code: segment) {
                Text(segment)
                    .tagStyle(.medium, background: colors.background, foreground: colors.foreground)
            }
            // A status's words come from the catalogue (`client.status.<code>`),
            // its colours from the brand — the app's default badge without them.
            ForEach(client.statuses, id: \.self) { status in
                let colors = tagColors(for: .clientStatus, code: status)
                Text(LocalizedStringResource(stringLiteral: "client.status.\(status)"))
                    .tagStyle(
                        .medium,
                        background: colors?.background ?? Color(.Base.paper),
                        foreground: colors?.foreground ?? Color(.Base.ink)
                    )
            }
            if let number = client.externalId {
                copyButton(for: number)
            }
        }
        // The mockup's row: the 44 pt of the number's button, the tags in its
        // middle — 17 pt under the store line, 23 over the actions.
        .frame(minHeight: 44)
    }

    /// The colours the brand gave `key`'s value `code`, found among the rows
    /// fetched; `nil` when it does not list the value or has not coloured it.
    private func tagColors(for key: FieldValue.Key, code: String) -> (background: Color, foreground: Color)? {
        let id = FieldValue.identifier(for: key, value: code)
        return tagValues.first { $0.id == id }?.tagColors
    }

    /// The number and a copy icon: a touch on either puts the number on the
    /// pasteboard, confirmed by a tap in the hand — nothing on screen says
    /// it. The icon's 44 pt target leaves the line's height alone
    /// (`.tapTarget`).
    private func copyButton(for number: String) -> some View {
        Button {
            UIPasteboard.general.string = number
            copies += 1
        } label: {
            HStack(spacing: 6) {
                Text("ID \(number)")
                    .appFont(.rowDetail)
                Image(systemName: "square.on.square")
                    .font(.footnote)
                    .tapTarget(drawnSize: Self.copyIconSize)
            }
            .foregroundStyle(Color(.OnSurface.textSecondary))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: copies)
        .accessibilityLabel(String(localized: "Copy client ID \(number)"))
    }
}

// MARK: - Previews

// The mockup's client; a name long enough to be shrunk and cut, with a
// coloured status and one in the default badge, no segment and no advisor;
// a client with neither a store, a status nor a number, the name alone.
// Alone, with no bar to land in, the name stays in the page. The trait
// brings the segments' and statuses' colours.
#Preview("Names", traits: .searchOptionsSampleData) {
    VStack(spacing: 0) {
        ProfileIdentitySection(client: ClientProfileSample.client, scroll: ProfileHeaderScroll())
        ProfileIdentitySection(
            client: ClientItem(
                id: "2", externalId: "1000133342", firstName: "Alexandra", lastName: "Montgomery-Fitzgerald",
                storeName: "Regent Street", salutation: "misses", statuses: ["new", "awaitingReply"]
            ),
            scroll: ProfileHeaderScroll()
        )
        ProfileIdentitySection(
            client: ClientItem(id: "3", firstName: "Clara", lastName: "Duval", salutation: "miss"),
            scroll: ProfileHeaderScroll()
        )
    }
    .padding(.horizontal, AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .ambientBackground()
}
