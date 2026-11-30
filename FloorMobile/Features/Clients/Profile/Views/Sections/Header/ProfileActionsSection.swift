//
//  ProfileActionsSection.swift
//  FloorMobile
//

import SwiftUI

/// The four actions under a client's name, in their profile — Message, Call,
/// Book, Tasks —, each an icon and a word on glass, with the count of what
/// waits behind it in a badge. The pinned header of the page's section
/// (`ClientProfileView`): they scroll up with the page, then stay under the
/// bar, where they go from large to small as the scroll goes on
/// (`ProfileHeaderScroll.actionsProgress`, `ProfileActionLayout`).
///
/// In a slot of one height, the large one, whatever the buttons' size: the
/// content below never moves because the buttons changed, and the scroll
/// view's insets stay as they are. The row stands 6 pt down in it
/// (`topInset`): the bar's buttons end at 106 pt and the header pins at 116
/// (measured on iOS 27.2), so the small buttons sit 16 pt under the bar's,
/// and a badge, which rises 5 pt over its button, stays below the line the
/// bar's veil stops at. At the mockup's 8 pt the badge went under that veil
/// and the buttons looked stuck to the bar (seen on screen by the user,
/// 22/11).
///
/// The buttons are drawn here, row and buttons one view (the user's choice,
/// 22/11). Not `QuickActionButton`, the round icon with its caption below:
/// another drawing, without a badge, that does not change shape.
///
/// The badge is drawn too, in iOS's red: iOS's own (`.badge`) shows in list
/// rows, bars and menus only, never on a button of the page. The one colour
/// of this design taken outside the catalogue, so both count badges of the
/// Clients tab — this one and the filter button's — are the same red (the
/// user's choice, 22/11).
///
/// No action yet: each one's own plan gives it one.
struct ProfileActionsSection: View {
    /// Between two buttons.
    private static let spacing: CGFloat = 8
    /// How far down its slot the row stands: room for a badge over the
    /// buttons, and air under the bar once they are pinned. Read by the veil
    /// behind them and by what stands above (`ProfileHeaderVeil`,
    /// `ProfileIdentitySection`).
    static let topInset: CGFloat = 6
    /// The corners of the glass, large and small: at 44 pt, a capsule's.
    private static let cornerRadius: CGFloat = 22
    /// The icon's size, large.
    private static let iconSize: CGFloat = 19
    /// The badge's height and least width, and how far it stands out of its
    /// button's top trailing corner.
    private static let badgeSize: CGFloat = 20
    private static let badgeOverhang: CGFloat = 5

    /// The messages the client sent that no one has read.
    let unreadMessages: Int
    /// The tasks open about the client.
    let openTasks: Int
    let scroll: ProfileHeaderScroll

    /// One of the four actions: what its button shows and says.
    private struct Action: Identifiable {
        let title: String
        let systemImage: String
        /// What waits behind the action; no badge at 0.
        var count = 0
        /// The action and its count in words: the badge alone says nothing
        /// to VoiceOver.
        let accessibilityLabel: String

        var id: String { systemImage }
    }

    /// The four actions, in the mockup's order.
    private var actions: [Action] {
        [
            Action(
                title: String(localized: "Message"), systemImage: "message", count: unreadMessages,
                accessibilityLabel: unreadMessages > 0
                    ? String(localized: "Message, \(unreadMessages) unread") : String(localized: "Message")
            ),
            Action(
                title: String(localized: "Call"), systemImage: "phone",
                accessibilityLabel: String(localized: "Call")
            ),
            Action(
                title: String(localized: "Book"), systemImage: "calendar",
                accessibilityLabel: String(localized: "Book an appointment")
            ),
            Action(
                title: String(localized: "Tasks"), systemImage: "checkmark.square", count: openTasks,
                accessibilityLabel: openTasks > 0
                    ? String(localized: "Tasks, \(openTasks) open") : String(localized: "Tasks")
            )
        ]
    }

    var body: some View {
        // Four glasses in one container, as Apple asks of several; at no
        // spacing, so they stay four (the same drawing as without, tried).
        GlassEffectContainer(spacing: 0) {
            HStack(alignment: .top, spacing: Self.spacing) {
                ForEach(actions) { action in
                    button(action)
                }
            }
        }
        // The badges over the whole row, outside the container, each at the
        // top trailing corner of its button's column: drawn on its button,
        // inside the container, a badge came out under the glass on the
        // user's screen (22/11) — though over it on iOS 27.2's simulator.
        .overlay {
            HStack(alignment: .top, spacing: Self.spacing) {
                ForEach(actions) { action in
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .overlay(alignment: .topTrailing) {
                            if action.count > 0 {
                                badge(action.count)
                            }
                        }
                }
            }
            .allowsHitTesting(false)
        }
        .frame(height: ProfileActionLayout.largeHeight, alignment: .top)
        .padding(.top, Self.topInset)
        .background(alignment: .top) {
            ProfileHeaderVeil(place: .actions, scroll: scroll)
                .padding(.horizontal, -AppSpacing.screenInset)
        }
        // Past it, four words no longer fit side by side.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// One action's button: its icon and its word on glass, where the scroll
    /// puts them. Its badge is the row's to draw, over the glass (`body`).
    private func button(_ action: Action) -> some View {
        Button {} label: {
            ProfileActionLayout(progress: scroll.actionsProgress) {
                Image(systemName: action.systemImage)
                    .font(.system(size: Self.iconSize))
                    .scaleEffect(ProfileActionLayout.iconScale(at: scroll.actionsProgress))
                Text(action.title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(.Base.ink))
        .glassEffect(.regular, in: .rect(cornerRadius: Self.cornerRadius))
        .accessibilityLabel(action.accessibilityLabel)
    }

    /// A count, white on red, ringed in white so it reads over the glass and
    /// the page alike.
    private func badge(_ count: Int) -> some View {
        Text(count, format: .number)
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .frame(minWidth: Self.badgeSize, minHeight: Self.badgeSize)
            .background(.red, in: .capsule)
            .overlay {
                Capsule().strokeBorder(.white.opacity(0.95), lineWidth: 2).padding(-2)
            }
            .offset(x: Self.badgeOverhang, y: -Self.badgeOverhang)
            .accessibilityHidden(true)
    }
}

/// Where an action button puts its icon and its word, from large — the icon
/// over the word, in 68 pt — to small — the icon beside the word, in 44 pt —,
/// as the two mockups draw them ("Fiche client — Profile", "Fiche client ·
/// scrollé").
///
/// One button that changes shape rather than two that swap: `progress`
/// follows the scroll, so the icon and the word slide from their first place
/// to their second at the finger's pace — a swap, even animated, read as a
/// jump (tried, 22/11). They go sideways first, then onto one line: on
/// straight paths the icon crossed the word halfway.
///
/// A type of ours, on Apple's `Layout`: no stack of SwiftUI's goes from
/// vertical to horizontal by degrees. In the section's file, which alone
/// uses it, and not private: its placement is a static, pure function,
/// tested without a view (`ProfileActionLayoutTests`), as `FlowLayout`'s is.
///
/// Takes two views, the icon then the word.
nonisolated struct ProfileActionLayout: Layout {
    /// The button's height, large and small.
    static let largeHeight: CGFloat = 68
    static let smallHeight: CGFloat = 44
    /// Between the icon and the word, one over the other, then side by side.
    static let stackSpacing: CGFloat = 6
    static let rowSpacing: CGFloat = 5
    /// The icon's size once small, as a share of its large one: the caller
    /// scales it so (`iconScale(at:)`), and the row is centred on that width.
    static let smallIconScale: CGFloat = 0.8
    /// Between the button's sides and its word, at the least.
    static let inset: CGFloat = 6
    /// The share of the way at which the icon and the word have finished
    /// going sideways, and the one at which they start coming onto one line.
    static let sidewaysEnd: CGFloat = 0.6
    static let verticalStart: CGFloat = 0.25

    /// From 0, large, to 1, small.
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.replacingUnspecifiedDimensions().width, height: Self.height(at: progress))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let icon = subviews[0].sizeThatFits(.unspecified)
        // The word keeps one size all the way: the room it has beside the
        // icon, the lesser of its two places.
        let wordRoom = max(bounds.width - 2 * Self.inset - icon.width * Self.smallIconScale - Self.rowSpacing, 0)
        let wordProposal = ProposedViewSize(width: wordRoom, height: nil)
        let word = subviews[1].sizeThatFits(wordProposal)

        let placement = Self.placement(progress: progress, icon: icon, word: word, width: bounds.width)
        subviews[0].place(
            at: CGPoint(x: bounds.minX + placement.icon.x, y: bounds.minY + placement.icon.y),
            anchor: .center, proposal: .unspecified
        )
        subviews[1].place(
            at: CGPoint(x: bounds.minX + placement.word.x, y: bounds.minY + placement.word.y),
            anchor: .center, proposal: wordProposal
        )
    }

    // MARK: - Rules

    /// Where the icon and the word stand, by their centres, from the
    /// button's top-leading corner.
    struct Placement: Equatable {
        var icon: CGPoint
        var word: CGPoint
    }

    /// The button's height: from large to small, with the scroll.
    static func height(at progress: CGFloat) -> CGFloat {
        largeHeight - (largeHeight - smallHeight) * unit(progress)
    }

    /// How large the icon is drawn, as a share of its large size.
    static func iconScale(at progress: CGFloat) -> CGFloat {
        1 - (1 - smallIconScale) * unit(progress)
    }

    /// Where the icon and the word of sizes `icon` and `word` stand in a
    /// button `width` wide: at 0, one over the other, centred in the large
    /// height; at 1, side by side — the icon at its small size —, centred in
    /// the small one; in between, sideways until `sidewaysEnd`, onto one line
    /// from `verticalStart`. A progress outside 0…1 stands at the nearer end.
    static func placement(progress: CGFloat, icon: CGSize, word: CGSize, width: CGFloat) -> Placement {
        let progress = unit(progress)
        let middle = width / 2

        let stackTop = (largeHeight - (icon.height + stackSpacing + word.height)) / 2
        let largeIcon = CGPoint(x: middle, y: stackTop + icon.height / 2)
        let largeWord = CGPoint(x: middle, y: stackTop + icon.height + stackSpacing + word.height / 2)

        let smallIconWidth = icon.width * smallIconScale
        let rowWidth = smallIconWidth + rowSpacing + word.width
        let smallIcon = CGPoint(x: middle - rowWidth / 2 + smallIconWidth / 2, y: smallHeight / 2)
        let smallWord = CGPoint(x: middle + rowWidth / 2 - word.width / 2, y: smallHeight / 2)

        let sideways = min(progress / sidewaysEnd, 1)
        let vertical = max((progress - verticalStart) / (1 - verticalStart), 0)
        func between(_ large: CGPoint, _ small: CGPoint) -> CGPoint {
            CGPoint(x: large.x + (small.x - large.x) * sideways, y: large.y + (small.y - large.y) * vertical)
        }
        return Placement(icon: between(largeIcon, smallIcon), word: between(largeWord, smallWord))
    }

    private static func unit(_ value: CGFloat) -> CGFloat {
        min(max(value, 0), 1)
    }
}

// MARK: - Previews

/// The actions as the scroll leaves them `progress` of the way to small.
@MainActor
private func previewActions(at progress: CGFloat) -> some View {
    let scroll = ProfileHeaderScroll()
    scroll.measure(identityHeight: 100)
    scroll.scrolled(to: 100 + ProfileHeaderScroll.actionsTravel * progress)
    return ProfileActionsSection(unreadMessages: 1, openTasks: 2, scroll: scroll)
}

// Large, halfway and small — the veil behind them coming in.
#Preview("Large to small") {
    VStack(spacing: 24) {
        previewActions(at: 0)
        previewActions(at: 0.5)
        previewActions(at: 1)
    }
    .padding(AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .ambientBackground()
}
