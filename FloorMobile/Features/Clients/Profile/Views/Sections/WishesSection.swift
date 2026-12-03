//
//  WishesSection.swift
//  FloorMobile
//

import SwiftUI

/// The two lists the section shows.
private enum WishList {
    case wishlist
    case waitlist
}

/// What the client would like and what they wait for, on their profile, as
/// the mockup draws it ("Client — Profile, complete"): their wishlist and
/// their waitlist, one card, a row a product — its picture, its name, its
/// variant and how long ago it was added, and on the waitlist "Arrived" once
/// it is in their store.
///
/// With both lists, the section is "Wished for" (the mockup's "Wants",
/// renamed by the user, 01/12) and iOS's segmented control shows one or the
/// other, each with its count — the mockup draws its own capsule, with an
/// icon and a grey count: iOS's shows text alone (tried on iOS 27.2, 01/12),
/// and the user chose it, as "Profile / Activity" above. With one list only,
/// the section takes its name and shows it, with no control (his decision,
/// 01/12). With none, the page shows no section: "To complete" offers both.
///
/// "Add" opens iOS's menu, to add to either list, whatever the section
/// shows. No price and no place in the line: `client/{id}` sends neither
/// (asked of the server, 01/12). Nothing opens yet: the menu's choices and
/// the rows do nothing.
struct WishesSection: View {
    let wishlist: ClientWishlist
    let waitlist: ClientWaitlist

    /// The list the control shows, when there are both.
    @State private var chosen = WishList.wishlist

    var body: some View {
        // Nothing with both lists empty: "To complete" offers them.
        if !wishlist.items.isEmpty || !waitlist.items.isEmpty {
            content
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            ProfileSectionHeader(title: title) {
                Menu {
                    Button(String(localized: "Add to wishlist"), systemImage: "heart") {}
                    Button(String(localized: "Add to waitlist"), systemImage: "clock") {}
                } label: {
                    ProfileSectionAddLabel()
                }
                .buttonStyle(.plain)
                .accessibilityLabel(String(localized: "Add to the wishlist or the waitlist"))
            }

            if hasBoth {
                Picker(String(localized: "List"), selection: $chosen) {
                    Text("Wishlist \(wishlist.items.count)").tag(WishList.wishlist)
                    Text("Waitlist \(waitlist.items.count)").tag(WishList.waitlist)
                }
                .pickerStyle(.segmented)
                // iOS's large size, as "Profile / Activity".
                .controlSize(.large)
                .padding(.bottom, 10)
            }

            VStack(spacing: 0) {
                switch shown {
                case .wishlist:
                    ForEach(wishlist.items) { item in
                        WishlistRow(item: item)
                        if item.id != wishlist.items.last?.id {
                            CardDivider(inset: 0)
                        }
                    }
                case .waitlist:
                    ForEach(waitlist.items) { item in
                        WaitlistRow(item: item)
                        if item.id != waitlist.items.last?.id {
                            CardDivider(inset: 0)
                        }
                    }
                }
            }
            // The mockup's margins inside the card.
            .padding(.horizontal, AppSpacing.cardInset)
            .padding(.vertical, 4)
            .cardStyle()
        }
    }

    /// Whether the client has both lists, and the control to choose.
    private var hasBoth: Bool {
        !wishlist.items.isEmpty && !waitlist.items.isEmpty
    }

    /// The list shown: the one chosen with both, else the one there is.
    private var shown: WishList {
        if hasBoth { chosen } else if wishlist.items.isEmpty { .waitlist } else { .wishlist }
    }

    /// "Wished for" over both lists, else the name of the one there is.
    private var title: String {
        if hasBoth { return String(localized: "Wished for") }
        return shown == .wishlist ? String(localized: "Wishlist") : String(localized: "Waitlist")
    }
}

/// A product on the wishlist: its picture, its name over its variant's traits
/// and how long ago it was added — "green · S · 5 months ago". A button, for
/// what it will open; it does nothing yet.
private struct WishlistRow: View {
    let item: ClientWishlist.Item

    var body: some View {
        Button {} label: {
            HStack(spacing: 12) {
                ProductThumbnail(url: item.imageURL, size: 48, cornerRadius: 12)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.productName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(.Base.ink))
                    Text((item.spec.map(\.value) + [item.addedAt.formatted(.relative(presentation: .numeric))])
                        .joined(separator: " · "))
                        .appFont(.rowDetail)
                        .foregroundStyle(Color(.OnSurface.textSecondary))
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // The mockup's row.
            .frame(minHeight: 76)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

/// A product on the waitlist: its picture, its name over its variant's traits
/// and how long ago it was added — "navy · M · 6 months ago" —, and
/// "Arrived" on the right once it is in the client's store. A button, for
/// what it will open; it does nothing yet.
private struct WaitlistRow: View {
    let item: ClientWaitlist.Item

    var body: some View {
        Button {} label: {
            HStack(spacing: 12) {
                ProductThumbnail(url: item.imageURL, size: 48, cornerRadius: 12)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.productName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(.Base.ink))
                    Text((item.spec.map(\.value) + [item.addedAt.formatted(.relative(presentation: .numeric))])
                        .joined(separator: " · "))
                        .appFont(.rowDetail)
                        .foregroundStyle(Color(.OnSurface.textSecondary))
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                if item.availability == "in_stock" {
                    HStack(spacing: 6) {
                        Circle()
                            .frame(width: 6, height: 6)
                            .accessibilityHidden(true)
                        Text("Arrived")
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(.Status.Fill.success))
                }
            }
            // The mockup's row.
            .frame(minHeight: 76)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews

private let previewWishlist = ClientWishlist(items: [
    .init(
        id: "w1", productId: "p1", variantId: "v1", productName: "ROBE SOLÈNE", imageURL: nil,
        spec: [ProductSpec(key: "color", value: "green"), ProductSpec(key: "size", value: "S")],
        origin: "manual", availability: "waiting", inStockSince: nil, addedAt: .now.addingTimeInterval(-7 * 86_400)
    ),
    .init(
        id: "w2", productId: "p2", variantId: nil, productName: "DOUDOUNE ALEXA", imageURL: nil, spec: [],
        origin: "manual", availability: "waiting", inStockSince: nil, addedAt: .now.addingTimeInterval(-40 * 86_400)
    ),
])

private let previewWaitlist = ClientWaitlist(items: [
    .init(
        id: "a1", productId: "p3", variantId: "v3", productName: "Pull PEACE", imageURL: nil,
        spec: [ProductSpec(key: "color", value: "old-pink")],
        origin: "manual", availability: "in_stock", inStockSince: .now, addedAt: .now.addingTimeInterval(-11 * 86_400)
    ),
    .init(
        id: "a2", productId: "p4", variantId: "v4", productName: "VESTE ACACIA", imageURL: nil,
        spec: [ProductSpec(key: "color", value: "lagoon-blue")],
        origin: "manual", availability: "waiting", inStockSince: nil, addedAt: .now.addingTimeInterval(-29 * 86_400)
    ),
])

// Both lists, then the waitlist alone.
#Preview("Wished for") {
    ScrollView {
        VStack(spacing: 0) {
            WishesSection(wishlist: previewWishlist, waitlist: previewWaitlist)
            WishesSection(wishlist: ClientWishlist(items: []), waitlist: previewWaitlist)
        }
        .padding(.horizontal, AppSpacing.screenInset)
    }
    .ambientBackground()
}
