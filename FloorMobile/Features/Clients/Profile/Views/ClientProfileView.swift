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
///   what was written about them (`ProfileNotesSection`). The mockup's
///   "Purchases" is not built yet.
///
/// On made-up data while it is built (the user's decision, 22/11):
/// `ClientProfileSample`, the mockup's client, whoever was opened — what
/// their profile has not completed too, from a made-up `ClientProfile`
/// (`ClientProfileSample.profile`), the model the real data will fill. So the
/// page reads nothing from the server yet — not the client's details, their
/// summary nor their timeline (`ClientProfile`, `ClientService`) — and
/// neither shows the row it was opened from (`card`) nor edits the client
/// (`ClientEditorView`, `onSave`): each comes back with the real data, the
/// details' "Edit" opening the editor again. The route and the list still
/// hand both over, so nothing changes there when they do. One thing is
/// real: "Save to phone" writes the made-up client into the phone's
/// contacts (`PhoneContactService`), and what it has to say stands over the
/// page (`alert`).
///
/// How the header folds:
/// - The bar is iOS's, its title inline: back, the name's place
///   (`ProfileNameLanding`), "+" and the star. The large name is not the
///   bar's large title — iOS's does not go with actions pinned under the bar
///   (tried on iOS 27.2, 22/11).
/// - One name: drawn over the page, under the bar's buttons, it goes from its
///   room in the page into the bar's place as the page scrolls, up, sideways
///   and smaller in a straight line (`ProfileHeaderName`).
/// - The actions are the pinned header of the page's one section: they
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
    /// The row the list showed; not shown while the page is on made-up data.
    let card: ClientItem?
    /// Told the client as the server has them after a saved edit; not called
    /// while the page has no "Edit".
    let onSave: (ClientItem) -> Void

    @Environment(AppSession.self) private var session
    @Environment(AppServices.self) private var services

    /// What the header does as the page scrolls, read by each of its pieces.
    @State private var scroll = ProfileHeaderScroll()
    /// The tab shown under the actions.
    @State private var tab = ProfileTab.profile
    /// What a section has to say over the whole page: "Save to phone"'s
    /// refused access, its failed write.
    @State private var alert: FloorAlert?
    /// Whether this navigation already recorded its view.
    @State private var viewRecorded = false

    init(clientID: String, card: ClientItem? = nil, onSave: @escaping (ClientItem) -> Void) {
        self.clientID = clientID
        self.card = card
        self.onSave = onSave
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                ProfileIdentitySection(
                    name: ClientProfileSample.name,
                    storeLine: ClientProfileSample.storeLine,
                    segment: ClientProfileSample.segment,
                    isRecent: ClientProfileSample.isRecent,
                    clientNumber: ClientProfileSample.clientNumber,
                    scroll: scroll
                )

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
                        ProfileSummarySection(
                            summary: ClientProfileSample.summary,
                            actions: ClientProfileSample.summaryActions
                        )
                        // No action yet: the case touched will open its quick
                        // entry — the waitlist's, the wishlist's —, each with
                        // its own plan. The section draws nothing when nothing
                        // is missing.
                        ProfileToCompleteSection(items: ClientProfileSample.profile.notCompleted) { _ in }
                        ProfileDetailsSection(
                            client: ClientProfileSample.client,
                            contacts: services.contacts,
                            alert: $alert
                        )
                        ProfilePreferencesSection(
                            stated: ClientProfileSample.statedPreferences,
                            workedOut: ClientProfileSample.workedOutPreferences
                        )
                        ProfileNotesSection(
                            notes: ClientProfileSample.notes,
                            total: ClientProfileSample.notesTotal
                        )
                    case .activity:
                        // Nothing yet: empty room as high as the page shows
                        // under the folded header, so the header can fold,
                        // and stays folded when the tab is changed under it.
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
            .padding(.horizontal, AppSpacing.screenInset)
            // Past the side margins: x in it is the screen's.
            .coordinateSpace(ProfileHeaderScroll.contentSpace)
            .padding(.bottom, 32)
        }
        // Over the page and under the bar's buttons, which are iOS's.
        .overlay(alignment: .top) {
            ProfileHeaderVeil(place: .bar, scroll: scroll)
        }
        // Over the veil too, so it reads as it reaches the bar.
        .overlay {
            ProfileHeaderName(name: ClientProfileSample.name, place: .travelling, scroll: scroll)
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
        .navigationTitle(ClientProfileSample.name)
        .toolbarTitleDisplayMode(.inline)
        .toolbar { barItems }
        .floorAlert($alert)
        .onAppear(perform: recordViewOnce)
    }

    // MARK: - Bar

    /// The name's place, then "+" and the star, each in its own glass. No
    /// action yet: adding to a client and favourites have their own plans.
    @ToolbarContentBuilder
    private var barItems: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            ProfileNameLanding(name: ClientProfileSample.name, scroll: scroll)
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

/// The name's place in the bar: where the name travelling from the page
/// lands (`ProfileHeaderName`), measured here
/// (`ProfileHeaderScroll.measure(landingFrame:)`). It draws nothing — the
/// name is drawn over the page —, so no font here to keep in step with the
/// name's: its size in the bar is the name's to say.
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
/// The name for VoiceOver once it is in the bar, as the page's own name is
/// until then: down the page, the name is found where it is drawn.
///
/// A view of its own, in the page's file: reading the scroll here, the page
/// itself is not drawn again as the name travels.
private struct ProfileNameLanding: View {
    let name: String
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
            // A clear colour is no element of its own: made one, it reads the
            // name.
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isHeader)
            .accessibilityHidden(scroll.nameProgress < 1)
    }
}

// MARK: - Previews

// The trait brings the session and the services the page records its view
// with: the request fails, as without a server, and is only logged.
#Preview("Header", traits: .searchOptionsSampleData) {
    NavigationStack {
        ClientProfileView(clientID: "1") { _ in }
    }
}
