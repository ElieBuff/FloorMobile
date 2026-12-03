//
//  ClientsView.swift
//  FloorMobile
//

import SwiftData
import SwiftUI

/// The Clients tab: the associate's own clients — their store's today, as the
/// server sets it — under the large title "All my clients", how many they
/// are below it, and the header's three buttons.
///
/// The subtitle's totals are the server's (decision of 18/11): the
/// associate's own (`bookTotal`), asked on entry (`client/count`), and the
/// filters' (`filteredTotal`), which "Sort & filter" hands back with them on
/// "Show" — it has just counted it — rather than the list asking again
/// (`apply`). Nothing shows until the server has answered.
///
/// The server is the list's only source — the device keeps no client
/// (decision of 19/11): `ClientService.searchClients`, with the sort and the
/// filters picked in "Sort & filter" (`options`), a page at a time
/// (`PagedSearchList`), each client a `ClientRow` — and with the name typed
/// in the search field, under the title. Touched, the field shows the
/// associate's recent clients instead, until three characters are typed
/// (`showsRecents`).
///
/// Opening the tab shows a spinner until the server answers, and a first
/// page the server fails shows the failure in the list's place — both the
/// list's own (`PagedSearchList`). The request is interactive
/// (`Endpoint.interactive`): without a connection it fails as soon as it is
/// sent, with a silent server once `APIClient`'s short timeout runs out.
///
/// An edit saved from a profile shows at once: the client takes their row's
/// place in the list's pages, held here (`pages`), and in the recent clients.
/// No profile saves an edit while the page is rebuilt on made-up data
/// (`ClientProfileView`, 22/11): this is back with its "Edit".
struct ClientsView: View {
    /// The fewest characters, spaces aside, a search sends to the server,
    /// which refuses fewer: below it, the server is asked without the text.
    private static let searchMinimumLength = 3
    /// What an empty list says when nothing narrows it.
    private static let noClients = (title: String(localized: "No clients yet"), systemImage: "person.2")

    /// What the search field holds. The field sits under the title and folds
    /// away as the list scrolls (decision of 15/11): it searches a name inside
    /// the list on screen, with its sort and its filters, where the Search tab
    /// searches everything.
    @State private var query = ""
    /// Whether the search field is active: touched, risen into the bar, until
    /// "Cancel".
    @State private var isSearching = false
    /// The associate's recent clients, the latest viewed first, which the
    /// active field shows until three characters are typed. Kept in memory,
    /// never in the store (decision of 15/11), and asked again each time the
    /// list comes on screen (`refreshRecents`); empty until they first come.
    /// A client edited from their profile takes their place here at once,
    /// whatever the server then answers.
    @State private var recents: [ClientItem] = []
    /// The list's pages, held here and lent to the list (`PagedSearchList`):
    /// above the list and the profiles it opens, so a profile's saved edit
    /// takes its row's place in them (`SearchPages.replace`), and they stay
    /// while the recent clients stand in for the list.
    @State private var pages = SearchPages<ClientItem>()
    /// The sort and the filters picked, as the server's search sends them:
    /// written by "Sort & filter"'s "Show" (`ClientSortFilterView`), opened
    /// by the bar's button.
    @State private var options = ClientSearchOptions()
    /// Whether "Sort & filter" is open.
    @State private var isSortingAndFiltering = false
    /// How many clients the associate has: the server's total without a
    /// filter (`client/count`), for the subtitle. Asked when the list comes
    /// on screen until it is known, then handed again by a "Show" without
    /// filters; `nil` until the server answers.
    @State private var bookTotal: Int?
    /// How many clients the filters picked keep, for the subtitle: handed by
    /// "Show" with them; `nil` without filters, and while not counted.
    @State private var filteredTotal: Int?
    /// The brand's segments, as `GET setup` stored them on the device at
    /// launch — read here, never fetched: each row's tag takes its client's.
    @Query(FieldValue.descriptor(for: .clientSegment)) private var segments: [FieldValue]

    @Environment(AppSession.self) private var session
    @Environment(AppServices.self) private var services

    /// The text the search sends: the field's, spaces around it aside, once it
    /// is long enough for the server — empty until then, so the first letters
    /// typed do not start the list over for nothing, nor a space typed after
    /// a word.
    private var text: String {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.count >= Self.searchMinimumLength ? trimmed : ""
    }

    /// Whether the recent clients stand in for the list: the field is active,
    /// fewer than `searchMinimumLength` characters are typed, and there are
    /// recent clients to show — without any, the list shows as before.
    private var showsRecents: Bool {
        isSearching && text.isEmpty && !recents.isEmpty
    }

    var body: some View {
        content
            .ambientBackground()
            .navigationTitle("All my clients")
            .toolbarTitleDisplayMode(.large)
            .navigationSubtitle(
                Self.subtitle(bookTotal: bookTotal, filteredTotal: filteredTotal, isFiltered: !options.filters.isEmpty)
            )
            // In the navigation bar's drawer: under the large title at the top
            // of the list, folded away as it scrolls — iOS shows it whenever
            // the list is at its top. The default placement shows no field at
            // all beside the Search tab, and none hides it at rest short of a
            // magnifier in the bar (measured on iOS 27.2, 15/11).
            .searchable(
                text: $query,
                isPresented: $isSearching,
                placement: .navigationBarDrawer(displayMode: .automatic),
                prompt: Text("Search")
            )
            .toolbar { headerButtons }
            // Full screen, not a sheet (decision of 18/11): closed by its
            // cross or by "Show", never by a swipe down, which would drop the
            // filters being picked. Its two sheets — "Voice search", "Your
            // description" — open over it at half height.
            .fullScreenCover(isPresented: $isSortingAndFiltering) {
                ClientSortFilterView(options: options, onShow: apply)
            }
            // The associate's total, asked on entry (decision of 18/11), and
            // on a later appearance only while it is still unknown.
            .task {
                guard bookTotal == nil, let total = await countClients(matching: []) else { return }
                bookTotal = total
            }
            .onAppear {
                // Back from a profile, the server has its view, that client
                // first. In a task of its own rather than `.task`, which the
                // list leaving would cancel: the answer is kept for later.
                Task { await refreshRecents() }
            }
            // On the stack's root content, never inside a lazy container (List,
            // LazyVStack), where it might never register — and here rather than
            // in `MainTabView`, so a profile's edit reaches the list's rows.
            .navigationDestination(for: ClientsRoute.self) { route in
                switch route {
                case .profile(let id, let clientCard):
                    ClientProfileView(clientID: id, clientCard: clientCard) { saved in
                        // Wherever the profile was opened from: the client
                        // may show in both.
                        pages.replace(saved)
                        recents.replace(saved)
                    }
                }
            }
    }

    // MARK: - Header

    /// The header's three buttons, each in its own glass: "‹ Lists" where a
    /// back button goes, sort-and-filter — under the number of filters
    /// picked — and add at the other end.
    @ToolbarContentBuilder
    private var headerButtons: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            // Where a back button goes, as the mockup draws it (15/11,
            // `C-Liste-Sous-Lists`): the list sits one step under the Lists
            // screen. No action yet (decision of 12/11): the saved lists' plan
            // gives it one — the Lists screen then pushes this list, and iOS's
            // own back button takes this one's place.
            Button {} label: {
                // A view of its own: in a bar, a `Label` shows its icon only.
                // The back chevron, then 10.6 pt before the title, as the
                // mockup draws them.
                HStack(spacing: 10.6) {
                    Image(systemName: "chevron.backward")
                        .fontWeight(.semibold)
                        .accessibilityHidden(true)
                    Text("Lists")
                }
            }
            .barButtonStyle()
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                isSortingAndFiltering = true
            } label: {
                // A view of its own, as for "Lists": the bar draws a plain
                // icon at its own size, whatever its font or scale.
                HStack { Image(systemName: "slider.horizontal.3") }
            }
            .accessibilityLabel(String(localized: "Sort and filter"))
            // How many filters are picked, in iOS's own badge: none at zero,
            // and VoiceOver reads the count after the label. Red, where the
            // mockup draws it in ink (`C-ListeFiltree`): no SwiftUI setting
            // recolours it (tried on iOS 27.2), and an ink one needs the
            // button to draw its own glass — for later (decision of 19/11).
            .badge(options.filters.count)
            .barButtonStyle()
        }
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
        ToolbarItem(placement: .topBarTrailing) {
            // No action yet (decision of 12/11): the client creation's plan gives it one.
            Button {} label: {
                HStack { Image(systemName: "plus") }
            }
            .accessibilityLabel(String(localized: "Add a client"))
            .barButtonStyle()
        }
    }

    /// The subtitle, from the server's totals alone: "42 in your book" without
    /// filters, as the mockup writes it (`C-Liste`), "12 of 42 clients" with
    /// them — nothing until the totals it needs are known, and for an empty
    /// book. With filters, the mockup writes "12 clients" (`C-ListeFiltree`)
    /// over the filters' pills: the list shows no pills (decision of 18/11),
    /// so the subtitle says itself that the list is filtered — "0 of 42
    /// clients" when the filters keep no one. Neither counts the list's
    /// text: the totals speak of the book and of the filters, not of a name
    /// searched.
    static func subtitle(bookTotal: Int?, filteredTotal: Int?, isFiltered: Bool) -> String {
        guard let bookTotal, bookTotal > 0 else { return "" }
        guard isFiltered else { return String(localized: "\(bookTotal) in your book") }
        guard let filteredTotal else { return "" }
        return String(localized: "\(filteredTotal) of \(bookTotal) clients")
    }

    /// What "Show" hands back from "Sort & filter": the sort and the filters,
    /// which start the list over, and their total when the screen had it —
    /// the list does not ask the server again for a total just counted
    /// (decision of 18/11). Without filters, that total is the associate's
    /// own. With filters and no total — "Show" touched before its count came
    /// back, or after one that failed —, it is asked once, here: no second
    /// try, a failure leaves the subtitle empty until the next "Show".
    private func apply(_ picked: ClientSearchOptions, total: Int?) {
        options = picked
        guard !picked.filters.isEmpty else {
            filteredTotal = nil
            if let total { bookTotal = total }
            return
        }
        filteredTotal = total
        guard total == nil else { return }
        // In a task of its own, as the recents': the list leaving for a
        // profile must not cancel it.
        Task {
            let counted = await countClients(matching: picked.filters)
            // Only for the filters still on the list.
            if options.filters == picked.filters { filteredTotal = counted }
        }
    }

    /// The server's total for `filters`, without the list's text; `nil` on
    /// any failure: a total is a hint, the subtitle goes without it.
    private func countClients(matching filters: [ClientFilterChoice]) async -> Int? {
        try? await services.clients.countClients(nil, filters: filters, using: session.api)
    }

    /// Asks the server for the recent clients (`ClientService.recentClients`)
    /// and takes them in place of those held, which stay on screen until
    /// then. A failure is ignored (decision of 15/11): the clients held stay,
    /// and the next appearance asks again.
    ///
    /// A profile closed within a second of opening may come back before its
    /// view has reached the server: that client is then first the next time.
    private func refreshRecents() async {
        if let clients = try? await services.clients.recentClients(using: session.api) {
            recents = clients
        }
    }

    // MARK: - List

    /// The clients — or, while the active field has no text worth sending,
    /// the recent ones. Leaving the recent clients by "Cancel" brings the
    /// list back as it was, without asking the server again: its pages
    /// stayed here (`pages`).
    @ViewBuilder
    private var content: some View {
        if showsRecents {
            recentClients
        } else {
            clientList
        }
    }

    /// The clients the search finds, in the sort's order; a text, a sort or
    /// a filter picked starts them over from their first page.
    private var clientList: some View {
        PagedSearchList(pages: $pages, query: text, restartingOn: options, emptyLabel: emptyResults) { text, cursor in
            // Without a text, the sort alone orders.
            try await services.clients.searchClients(
                text.isEmpty ? nil : text, options: options, after: cursor, using: session.api
            )
        } row: { clientLink($0) }
    }

    /// The recent clients, under "Recent", in the list's look, each opening
    /// its profile. Not `.searchSuggestions`, Apple's tool for what shows when
    /// a field is touched: a suggestion reacts to a tap only by filling the
    /// text (`searchCompletion`), never by opening a profile, and shows in the
    /// system's list rather than this one.
    private var recentClients: some View {
        List {
            Section {
                ForEach(recents) { client in
                    clientLink(client)
                        .insetGroupedRow()
                }
            } header: {
                Text("Recent")
                    .textCase(nil)
            }
        }
        .insetGroupedList()
    }

    /// A client's row, opening their profile on the card it shows, with the
    /// brand's segment its client's `segment` names: the same code, as the
    /// server writes both.
    private func clientLink(_ client: ClientItem) -> some View {
        NavigationLink(value: ClientsRoute.profile(id: client.id, clientCard: client)) {
            ClientRow(client: client, segment: FieldValue.named(client.segment, in: segments))
        }
        // No chevron: the mockup's rows have none. Here, not in `.insetGroupedList()`,
        // whose forms keep theirs (`FormPushRow`).
        .navigationLinkIndicatorVisibility(.hidden)
    }

    /// What an empty first page says, without a text: the filters matched no
    /// one, or — a sort alone — there is no client.
    private var emptyResults: (title: String, systemImage: String) {
        options.filters.isEmpty
            ? Self.noClients
            : (String(localized: "No clients match these filters"), "line.3.horizontal.decrease")
    }
}

// MARK: - Previews

// The preview's API client aims at a host that does not answer: the first
// page fails as without a connection, and the failure shows. The trait brings
// the store "Sort & filter" reads, the session and the services.
#Preview("Without a connection", traits: .searchOptionsSampleData) {
    NavigationStack {
        ClientsView()
    }
}
