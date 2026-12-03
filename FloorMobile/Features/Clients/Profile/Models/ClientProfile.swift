//
//  ClientProfile.swift
//  FloorMobile
//

import Foundation

/// A client's profile — the 360 view — as the profile page shows it: what
/// three calls bring, each where it stands (`Loadable`) — the details
/// (`client/{id}`: the card and six more parts, `Details`), the AI summary
/// (`client/{id}/summary`), the timeline (`client/{id}/timeline`, the
/// Activity tab).
///
/// The calls end at their own pace — the AI summary can take 40 s, or fail —
/// so none waits on another: the page keeps one `ClientProfile` and replaces
/// what a call brings as it ends, and what reads the rest is left as it is.
/// A plain value, never stored.
///
/// The page, rebuilt from the mockups section by section (the user's
/// decision, 22/11), asks for the three parts and reads two today: the
/// details — what the client likes (`preferenceTags`), what their profile
/// has not completed yet (`notCompleted`) — and the summary's brief. The
/// timeline is shown as its section comes back.
nonisolated struct ClientProfile: Sendable {
    /// The client whose profile it is.
    let clientID: String
    /// Who they are and what is known of them, as `client/{id}` serves it.
    var details: Loadable<Details> = .loading
    /// Their AI summary.
    var summary: Loadable<ClientSummary> = .loading
    /// What is planned with them and what happened.
    var timeline: Loadable<ClientTimeline> = .loading

    /// What `client/{id}` answers: the client's card and, beside it, their
    /// tastes, sizes, dates, household, wishlist, waitlist, latest
    /// transactions and latest notes — the card and eight more parts, of one
    /// answer, so of one state, in one `Loadable` (`details`). Its
    /// fields are `var`s: a write that answers with one part (a taste added
    /// answers with the tastes) will replace that part in the value loaded.
    nonisolated struct Details: Sendable, Equatable {
        /// The card, as every client route sends it.
        var client: ClientItem
        /// What the associates typed first, then what Tolby found.
        var preferences: [PersonPreference]
        /// One per kind, in the server's order of kinds.
        var sizes: [PersonSize]
        /// Their birthday and wedding anniversary first, then their other
        /// dates by date.
        var dates: [PersonDate]
        /// By relation, then the first added.
        var household: [HouseholdMember]
        /// What they would like.
        var wishlist: ClientWishlist
        /// What they wait for to come in.
        var waitlist: ClientWaitlist
        /// Their latest transactions, and what they bought in all.
        var transactions: ClientTransactions
        /// The latest notes written about them, and how many there are.
        var notes: ClientNotes
    }

    /// Why a part could not be loaded — the details', else the summary's,
    /// else the timeline's — or `nil` when none failed. One error for the
    /// page's one notice: parts that fail together, offline, fail alike.
    var firstError: (any Error)? {
        details.error ?? summary.error ?? timeline.error
    }

    /// Asks again for every part that failed — each back to `.loading`, which
    /// the page's loads wait on; a part on its way or loaded is left as it is.
    mutating func retryFailed() {
        if details.error != nil { details = .loading }
        if summary.error != nil { summary = .loading }
        if timeline.error != nil { timeline = .loading }
    }

    /// What the profile can have, and "To complete" offers when it has not,
    /// in the mockup's order. The case is what a touch hands to the page,
    /// which opens its quick entry. Their birthday and household, which the
    /// server now sends (`Details`), join in a plan of their own (the user's
    /// decision, 25/11).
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
            case .waitlist: profile.details.value?.waitlist.items.isEmpty == true
            case .wishlist: profile.details.value?.wishlist.items.isEmpty == true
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

nonisolated extension ClientProfile.Details {

    // MARK: - Display

    /// What the client likes, as "Preferences" shows it: their sizes, then
    /// their tastes, each as its tag says it (`displayText`), with who wrote
    /// it — `ai` for Tolby, whose tags are drawn apart. A taste with nothing
    /// to write is left out.
    var preferenceTags: [(origin: String, text: String)] {
        sizes.map { ($0.origin, $0.displayText) }
            + preferences.compactMap { preference in preference.displayText.map { (preference.origin, $0) } }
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
