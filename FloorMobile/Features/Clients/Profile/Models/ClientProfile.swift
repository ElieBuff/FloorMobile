//
//  ClientProfile.swift
//  FloorMobile
//

import Foundation

/// A client's profile — the 360 view — as the profile page shows it: what
/// three calls bring, each where it stands (`Loadable`) — the details
/// (`client/{id}`: the card, and the wishlist and waitlist the server sends
/// beside it), the AI summary (`client/{id}/summary`), the timeline
/// (`client/{id}/timeline`, the Activity tab).
///
/// The calls end at their own pace — the AI summary can take 40 s, or fail —
/// so none waits on another: the page keeps one `ClientProfile` and replaces
/// what a call brings as it ends, and what reads the rest is left as it is.
/// The two lists are set with the details, from the same answer. A plain
/// value, never stored.
///
/// Read by the page for one thing today, on made-up data while it is rebuilt
/// from the mockups, section by section (the user's decision, 22/11): what
/// the profile has not completed yet (`notCompleted`, from
/// `ClientProfileSample.profile`). Each call is made again as the section
/// that shows it comes back.
nonisolated struct ClientProfile: Sendable {
    /// The client whose profile it is.
    let clientID: String
    /// Who they are: the card, complete, as `client/{id}` serves it.
    var details: Loadable<ClientItem> = .loading
    /// Their AI summary.
    var summary: Loadable<ClientSummary> = .loading
    /// What is planned with them and what happened.
    var timeline: Loadable<ClientTimeline> = .loading
    /// What they would like: from the details' answer.
    var wishlist: Loadable<ClientWishlist> = .loading
    /// What they wait for to come in: from the details' answer.
    var waitlist: Loadable<ClientWaitlist> = .loading

    /// Why a part could not be loaded — the details', else the summary's,
    /// else the timeline's — or `nil` when none failed. One error for the
    /// page's one notice: parts that fail together, offline, fail alike. The
    /// lists come in the details' answer: its error stands for theirs.
    var firstError: (any Error)? {
        details.error ?? summary.error ?? timeline.error
    }

    /// Asks again for every part that failed — each back to `.loading`, which
    /// the page's loads wait on; a part on its way or loaded is left as it is.
    /// The lists come again with the details.
    mutating func retryFailed() {
        if details.error != nil { details = .loading }
        if summary.error != nil { summary = .loading }
        if timeline.error != nil { timeline = .loading }
    }

    /// What the profile can have, and "To complete" offers when it has not,
    /// in the mockup's order. The case is what a touch hands to the page,
    /// which opens its quick entry. Their birthday and household join once
    /// the server sends them (the user's decision, 25/11).
    nonisolated enum ToComplete: CaseIterable, Sendable {
        case waitlist
        case wishlist

        /// Whether the profile is known to lack it: its list arrived, empty.
        /// A list on its way, or failed, is not offered — not received is not
        /// empty. An empty wishlist says nothing is on it, not that nothing
        /// is wished: a wish Tolby noted without matching it to a product is
        /// no line (the server's rule).
        func isMissing(in profile: ClientProfile) -> Bool {
            switch self {
            case .waitlist: profile.waitlist.value?.items.isEmpty == true
            case .wishlist: profile.wishlist.value?.items.isEmpty == true
            }
        }
    }
}

nonisolated extension ClientProfile {

    // MARK: - To complete

    /// What the profile has not completed yet, as "To complete" offers it,
    /// in the mockup's order.
    var notCompleted: [ToComplete] {
        ToComplete.allCases.filter { $0.isMissing(in: self) }
    }
}

nonisolated extension ClientProfile.ToComplete {

    // MARK: - Display

    /// The word on its capsule.
    var label: String {
        switch self {
        case .waitlist: String(localized: "Waitlist")
        case .wishlist: String(localized: "Wishlist")
        }
    }

    /// What VoiceOver says: the word alone does not say a touch adds.
    var accessibilityLabel: String {
        switch self {
        case .waitlist: String(localized: "Add to the waitlist")
        case .wishlist: String(localized: "Add to the wishlist")
        }
    }
}
