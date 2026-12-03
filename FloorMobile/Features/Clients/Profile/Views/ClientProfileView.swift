//
//  ClientProfileView.swift
//  FloorMobile
//

import SwiftUI
import os

/// A client's profile, pushed from the client list: the page as the mockups
/// draw it ("Fiche client — Profile", "Fiche client · scrollé"), built one
/// section at a time — each a view of `Sections/`, called here in the
/// page's order:
/// - its header (`Sections/Header/`): who the client is
///   (`ProfileIdentitySection`), then the four actions
///   (`ProfileActionsSection`);
/// - its two tabs, iOS's segmented control: "Profile" and "Activity", the
///   second empty yet;
/// - under "Profile": what Tolby's intelligence says of the client
///   (`ProfileSummarySection`), what their profile has not completed
///   (`ProfileToCompleteSection`), how to reach them
///   (`ProfileDetailsSection`), what they like (`ProfilePreferencesSection`),
///   what they wish for (`WishesSection`), what they bought
///   (`PurchasesSection`), what was written about them
///   (`ProfileNotesSection`).
///
/// Partly on made-up data while it is built (the user's decision, 22/11):
/// `ClientProfileSample`, the mockup's client, whoever was opened. The page
/// does not read the client's summary nor their timeline yet
/// (`ClientProfile`, `ClientService`), and does not edit the client
/// (`ClientEditorView`, `onSave`): each comes back with the real data, the
/// details' "Edit" opening the editor again. The route and the list still
/// hand `onSave` over, so nothing changes there when it does.
///
/// What is real:
/// - from the row the list showed (`clientCard`): the client's name, their
///   store and advisor, their segment, statuses and number, and their
///   details — "Save to phone" writing them into the phone's contacts
///   (`PhoneContactService`), what it has to say standing over the page
///   (`alert`);
/// - from `client/{id}`, asked for as the page opens (`profile.details`):
///   what they like ("Preferences", shown once it is in), what they wish
///   for ("Wished for": their wishlist and waitlist), what they bought
///   ("Purchases"), what was written about them ("Notes") and what their
///   profile has not completed ("To complete");
/// - from `client/{id}/summary` (`profile.summary`): the brief of their AI
///   summary ("AI summary", Tolby at work while it is written), its next
///   step still the mockup's.
///
/// The page asks for the three parts of the profile as it opens, together —
/// the details, the summary and the timeline (`loadProfile`) —, the
/// timeline not shown yet. A part in hand is never asked for again, the page coming
/// back on screen included. Failed, a card at the top of the tab says so,
/// and "Try again" asks again for what failed.
///
/// How the header folds:
/// - The bar is iOS's, its title inline: back, the name's place
///   (`ProfileNameLanding`), "+" and the star. The large name is not the
///   bar's large title — iOS's does not go with actions pinned under the bar
///   (tried on iOS 27.2, 22/11).
/// - One name, the page's own: under the bar's buttons, it goes from its
///   place in the page into the bar's as the page scrolls, up, sideways and
///   smaller in a straight line (`ProfileHeaderName`).
/// - The header (`ProfileIdentitySection`) stands above the page's lazy
///   stack, not in it: the lazy stack lets go of its first rows once the
///   page has scrolled far, and the name would leave the bar with them
///   (seen on iOS 27.2, 30/11). It is drawn over the rest of the page, with
///   the bar's veil behind the name.
/// - The actions are the pinned header of the lazy stack's one section: they
///   scroll up with the page, then stay under the bar.
/// - The scroll sets the rest (`ProfileHeaderScroll`, held here and read by
///   each piece): the name's journey and the lines fading under it, the veil
///   behind the bar, late (`ProfileHeaderVeil`, iOS's own edge effect
///   hidden), the actions going small. A scroll never rests in the middle of
///   it (`ProfileHeaderSnap`).
/// - Nothing changes the scroll view's insets on the way: that stops a
///   finger's scroll.
///
/// Opening the page still records the view, for the associate's recent
/// clients, by the route's rules: once per navigation — a pushed page is a
/// new view, with a new `viewRecorded` —, in a task the screen never waits
/// on, and that outlives the page. Never queued offline: the endpoint is
/// interactive (`Endpoint.recordClientView`).
struct ClientProfileView: View {
    /// What the bar's buttons take of the page's width, around the name's
    /// place: the back button and its margin (60), "+" and the star with
    /// theirs (112), and 8 pt on each side of the name (measured on
    /// iOS 27.2). To change with the bar's buttons.
    fileprivate static let barButtonsWidth: CGFloat = 188
    /// What the space under the header is short of the page's height: the
    /// actions' slot, less what they lose, less 8 pt — so the page can
    /// always scroll to the end of the header's animations, and a little
    /// past it.
    private static let headerRoom =
        ProfileActionLayout.largeHeight - ProfileHeaderScroll.actionsTravel - 8

    let clientID: String
    /// The row the list showed: the client's name, until the client's
    /// details come back from the server. Unwrapped once, at the top of the
    /// page (`body`); a route without one — a deep link, none today — shows
    /// nothing yet.
    let clientCard: ClientItem?
    /// Told the client as the server has them after a saved edit; not called
    /// while the page has no "Edit".
    let onSave: (ClientItem) -> Void

    @Environment(AppSession.self) private var session
    @Environment(AppServices.self) private var services

    /// What the server has of the client: their details, their summary,
    /// their timeline.
    @State private var profile: ClientProfile
    /// How many times "Try again" was touched: each one loads again what
    /// failed.
    @State private var attempts = 0
    /// What the header does as the page scrolls, read by each of its pieces.
    @State private var scroll = ProfileHeaderScroll()
    /// The tab shown under the actions.
    @State private var tab = ProfileTab.profile
    /// What a section has to say over the whole page: "Save to phone"'s
    /// refused access, its failed write.
    @State private var alert: FloorAlert?
    /// Whether this navigation already recorded its view.
    @State private var viewRecorded = false

    init(clientID: String, clientCard: ClientItem? = nil, onSave: @escaping (ClientItem) -> Void) {
        self.clientID = clientID
        self.clientCard = clientCard
        self.onSave = onSave
        _profile = State(initialValue: ClientProfile(clientID: clientID))
    }

    var body: some View {
        Group {
            if let clientCard {
                page(of: clientCard)
            } else {
                ContentUnavailableView(String(localized: "No client to show"), systemImage: "person.crop.circle")
            }
        }
        .onAppear(perform: recordViewOnce)
        // Here, on a view that never changes: the page drawn again would
        // cancel the loads under way. Run again by "Try again" (`attempts`),
        // and each time the page comes back on screen — which asks only for
        // what is not in hand.
        .task(id: attempts) {
            await loadProfile()
        }
    }

    // MARK: - Page

    /// The profile of the client the list showed.
    private func page(of clientCard: ClientItem) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ProfileIdentitySection(client: clientCard, scroll: scroll)
                // Behind the name, which goes up into the bar.
                .background(alignment: .topLeading) {
                    ProfileHeaderVeil(place: .bar, scroll: scroll)
                }
                // Over the rest of the page: the name and the veil pass over
                // the rows and the pinned actions.
                .zIndex(1)

                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    Section {
                        Picker(String(localized: "View"), selection: $tab) {
                            Text("Profile").tag(ProfileTab.profile)
                            Text("Activity").tag(ProfileTab.activity)
                        }
                        .pickerStyle(.segmented)
                        // iOS's large size: the mockup's 48 pt.
                        .controlSize(.large)
                        // Under the actions, the mockup's.
                        .padding(.top, 24)

                        switch tab {
                        case .profile:
                            if let error = profile.firstError {
                                failureNotice(error)
                            }
                            ProfileSummarySection(
                                summary: profile.summary,
                                action: ClientProfileSample.summaryAction
                            )
                            // No action yet: the case touched will open its
                            // quick entry — the waitlist's, the wishlist's —,
                            // each with its own plan. The section draws
                            // nothing when nothing is missing.
                            ProfileToCompleteSection(items: profile.notCompleted) { _ in }
                            ProfileDetailsSection(
                                client: clientCard,
                                contacts: services.contacts,
                                alert: $alert
                            )
                            if let details = profile.details.value {
                                ProfilePreferencesSection(tags: details.preferenceTags)
                                WishesSection(wishlist: details.wishlist, waitlist: details.waitlist)
                                PurchasesSection(transactions: details.transactions)
                                ProfileNotesSection(notes: details.notes)
                            }
                        case .activity:
                            // Nothing yet: empty room as high as the page
                            // shows under the folded header, so the header
                            // can fold, and stays folded when the tab is
                            // changed under it.
                            Color.clear
                                .frame(minHeight: max(scroll.visibleSize.height - Self.headerRoom, 0))
                        }
                    } header: {
                        ProfileActionsSection(
                            unreadMessages: ClientProfileSample.unreadMessages,
                            openTasks: ClientProfileSample.openTasks,
                            scroll: scroll
                        )
                    }
                }
            }
            .padding(.horizontal, AppSpacing.screenInset)
            // Past the side margins: x in it is the screen's.
            .coordinateSpace(ProfileHeaderScroll.contentSpace)
            .padding(.bottom, 32)
        }
        .onScrollGeometryChange(for: CGFloat.self) { $0.offsetFromRest } action: { _, offset in
            scroll.scrolled(to: offset)
        }
        .onScrollGeometryChange(for: CGFloat.self) { $0.contentInsets.top } action: { _, height in
            scroll.barsHeight = height
        }
        // Already what shows between the bars, the insets left out.
        .onScrollGeometryChange(for: CGSize.self) { $0.containerSize } action: { _, size in
            scroll.visibleSize = size
        }
        .scrollTargetBehavior(ProfileHeaderSnap(end: scroll.headerEnd))
        .scrollEdgeEffectHidden(true, for: .top)
        .ambientBackground()
        .navigationTitle(clientCard.displayLabel)
        .toolbarTitleDisplayMode(.inline)
        .toolbar { barItems }
        .floorAlert($alert)
    }

    // MARK: - Bar

    /// The name's place, then "+" and the star, each in its own glass. No
    /// action yet: adding to a client and favourites have their own plans.
    @ToolbarContentBuilder
    private var barItems: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            ProfileNameLanding(scroll: scroll)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {} label: {
                HStack { Image(systemName: "plus") }
            }
            .accessibilityLabel(String(localized: "Add a gift, visit, note, wishlist or waitlist item"))
            .barButtonStyle()
        }
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
        ToolbarItem(placement: .topBarTrailing) {
            Button {} label: {
                HStack { Image(systemName: "star") }
            }
            .accessibilityLabel(String(localized: "Add to favourites"))
            .barButtonStyle()
        }
    }

    // MARK: - Loads

    /// Asks for the three parts of the profile at once — none waits on
    /// another: the AI summary can take 40 s.
    private func loadProfile() async {
        let clients = services.clients
        let api = session.api
        let id = clientID
        async let details: Void = load(\.details) { try await clients.details(id: id, using: api) }
        async let summary: Void = load(\.summary) { try await clients.summary(id: id, using: api) }
        async let timeline: Void = load(\.timeline) { try await clients.timeline(id: id, using: api) }
        _ = await (details, summary, timeline)
    }

    /// Asks for one part while it is on its way, and puts in what comes back.
    /// A part loaded or failed is left as it is: a page coming back does not
    /// ask again for what it has.
    private func load<Value>(
        _ part: WritableKeyPath<ClientProfile, Loadable<Value>>,
        _ fetch: () async throws -> Value
    ) async {
        guard profile[keyPath: part].isLoading else { return }
        do {
            profile[keyPath: part] = .loaded(try await fetch())
        } catch {
            // Leaving the page cancels the load, which `APIClient` reports as
            // a network error: not a failure — the part stays on its way,
            // asked for again when the page comes back.
            guard !Task.isCancelled else { return }
            profile[keyPath: part] = .failed(error)
        }
    }

    /// The one notice for what could not be loaded, with why, and "Try
    /// again", which asks for it again — the section that shows it hidden.
    private func failureNotice(_ error: any Error) -> some View {
        EmptySectionCard(
            icon: {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundStyle(Color(.OnCanvas.textPrimary))
                    .accessibilityHidden(true)
            },
            message: String(localized: "Part of this profile couldn't be loaded. \(error.localizedDescription)"),
            action: EmptySectionAction(label: String(localized: "Try again")) {
                profile.retryFailed()
                attempts += 1
            }
        )
        // One element for VoiceOver: the message, then its button.
        .accessibilityElement(children: .combine)
        .padding(.top, 24)
    }

    // MARK: - View record

    /// Records this navigation's view, once, without making the screen wait.
    /// A failure — no network, an unknown client — is logged, never shown:
    /// the associate has the profile to read, not a view to retry.
    private func recordViewOnce() {
        guard !viewRecorded else { return }
        viewRecorded = true
        let clients = services.clients
        let api = session.api
        let id = clientID
        Task {
            do {
                try await clients.recordView(of: id, using: api)
            } catch {
                AppLog.sync.error(
                    "Recording a client view failed: \(error.localizedDescription, privacy: .public)"
                )
            }
        }
    }
}

/// The two tabs of a client's profile, under the actions: who the client is,
/// and what happened with them.
private enum ProfileTab {
    case profile
    case activity
}

/// The name's place in the bar: where the name going up from the page
/// lands (`ProfileHeaderName`), measured here
/// (`ProfileHeaderScroll.measure(landingFrame:)`). It draws nothing — the
/// name is the page's —, so no font here to keep in step with the name's:
/// its size in the bar is the name's to say. Nothing for VoiceOver either:
/// the name is found in the page, where it is laid out.
///
/// After the back button, as the mockup draws it, not in the bar's middle.
/// iOS centres the title's area between the back button and the buttons on
/// the right, and centres in it whatever it is given: a view sized to its
/// content sits in the middle, a view wider than the area spills under the
/// buttons, and a leading bar item folds "+" and the star into a "…" menu
/// (all tried on iOS 27.2, 22/11). So the place gets the area's exact width
/// — the page's less the buttons' (`barButtonsWidth`) —, and its left edge
/// is where the name starts.
///
/// A view of its own, in the page's file: reading the scroll here, the page
/// itself is not drawn again when the page is measured.
private struct ProfileNameLanding: View {
    let scroll: ProfileHeaderScroll

    var body: some View {
        Color.clear
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                scroll.measure(landingFrame: frame)
            }
            // 3 pt more after the back button, 8 pt before "+": a long name
            // is cut clear of it.
            .padding(.leading, 3)
            .padding(.trailing, 8)
            .frame(width: max(scroll.visibleSize.width - ClientProfileView.barButtonsWidth, 0))
    }
}

// MARK: - Previews

// The trait brings the session and the services the page records its view
// with: the request fails, as without a server, and is only logged.
#Preview("Header", traits: .searchOptionsSampleData) {
    NavigationStack {
        ClientProfileView(clientID: "1", clientCard: ClientProfileSample.client) { _ in }
    }
}
