//
//  PagedSearchList.swift
//  FloorMobile
//

import SwiftUI

/// What the server finds for a query and its filters, a page at a time: the
/// first once the typing pauses — at once without a text —, the next as the
/// end of the list comes into
/// view, a spinner while one is on its way, and, when the first comes back
/// empty, the system's "No Results" — or, for a search without text, the
/// parent's own empty state (`emptyLabel`) — in the app's list look
/// (`.insetGroupedList()`).
///
/// A page that fails says "Search failed", with the error's message and "Try
/// again", which fetches it again. A first page — nothing of the search is on
/// screen — says it in the list's place (`LoadFailureView`), where a closed
/// alert would leave the screen empty; a next page raises it in an alert over
/// the list, and the pages above it stay. The shortest query the server
/// accepts is the parent's rule — it passes only a query worth sending.
///
/// Native inside — `.task(id:)`, `List`, `ContentUnavailableView.search`.
/// One caller since "All Brand" left with its screen (12/11), the client
/// list, and still a type of its own: its rules (`SearchPages`) are tested on
/// their own, and the Search tab's plan gives it its second caller back.
///
/// ```swift
/// @State private var pages = SearchPages<ClientItem>()
///
/// PagedSearchList(pages: $pages, query: text) {
///     try await services.clients.searchClients($0, after: $1, using: session.api)
/// } row: { client in
///     ClientRow(client: client, segment: ClientSegment.named(client.segment, in: segments))
/// }
/// ```
///
/// A search that depends on more than its text — a sort, filters — passes it
/// too, `PagedSearchList(pages: $pages, query: text, restartingOn: options)
/// { … }`: a change of it starts the search over from its first page, as a
/// new text does.
///
/// The pages are the parent's (`pages`), as a `NavigationStack`'s path can
/// be: it holds them in its `@State`, so it can write to them — a client
/// edited from its profile takes its row's place (`SearchPages.replace`) —,
/// and they outlive the list, which comes back to them as they were. They may
/// then be another search's, or never started: the list shows them as its own
/// search does (`shown`).
///
/// One `.task(id:)`, on the request the pages shown ask for, starts the
/// parent's over when they are not this search's (`SearchPages.start`), then
/// fetches — nothing else starts them. SwiftUI runs it when that request
/// changes — a new search's first page, the next page, a retry —, cancels the
/// one under way, cancels it too when the list goes away, and runs it again
/// every time the list comes back on screen (a tab switch, a push), which
/// `beginFetch` turns down for a page already there. Starting the pages
/// leaves the request shown as it was, so the task does not run twice: one
/// fetch for a search.
struct PagedSearchList<Item: Identifiable, Row: View>: View {
    /// The search's pages, the parent's: it holds them, so it can write to
    /// them, and they outlive the list.
    @Binding var pages: SearchPages<Item>
    /// What the server is asked for, as it is sent: the parent trims it.
    let query: String
    /// What else the search depends on — its sort, its filters. `nil` for a
    /// search on its text alone.
    let restartingOn: AnyHashable?
    /// What an empty first page shows for a search without text — a sort or
    /// filters alone, where the system's "No Results" would ask to check the
    /// spelling of a text no one typed. `nil` keeps "No Results".
    let emptyLabel: (title: String, systemImage: String)?
    /// One page of matches from a cursor (`nil` for the first page), and
    /// where the next one starts — `nil` once there is none. On the main
    /// actor, like a `Button`'s action: it is the parent's code, reading the
    /// parent's environment; the service it calls leaves the main actor on
    /// its own.
    let fetch: @MainActor (_ query: String, _ cursor: String?) async throws -> ([Item], String?)
    let row: (Item) -> Row

    /// Why the last first page failed, shown in the list's place while that
    /// page is still the one asked for and failed (`placeholder`).
    @State private var firstPageError: (any Error)?
    /// The alert of a next page that failed; a new search closes it.
    @State private var alert: FloorAlert?

    /// How long the typing must pause before the first page of a text is
    /// asked for.
    /// Computed: a generic type cannot store a static property.
    private static var debounce: Duration { .milliseconds(300) }

    // Written out: a private `@State` makes the memberwise init private too.
    init(
        pages: Binding<SearchPages<Item>>,
        query: String,
        restartingOn: AnyHashable? = nil,
        emptyLabel: (title: String, systemImage: String)? = nil,
        fetch: @escaping @MainActor (_ query: String, _ cursor: String?) async throws -> ([Item], String?),
        @ViewBuilder row: @escaping (Item) -> Row
    ) {
        _pages = pages
        self.query = query
        self.restartingOn = restartingOn
        self.emptyLabel = emptyLabel
        self.fetch = fetch
        self.row = row
    }

    /// The search as a whole: its query and what it restarts on. A change of
    /// it is a new search.
    private var search: AnyHashable {
        AnyHashable([AnyHashable(query), restartingOn])
    }

    /// The pages as this search shows them: the parent's when they are its
    /// own, else its own from nothing (`SearchPages.started`) — a spinner,
    /// never another search's list, until the task starts the parent's over.
    private var shown: SearchPages<Item> {
        pages.started(search)
    }

    var body: some View {
        // Read once: every part of the list shows the same pages.
        let shown = self.shown
        List {
            ForEach(shown.items) { item in
                row(item)
                    .insetGroupedRow()
                    .onAppearNearEnd(of: shown.items, item: item) {
                        pages.requestNextPage()
                    }
            }
            if shown.status == .loading, !shown.items.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
            }
        }
        .insetGroupedList()
        .overlay { placeholder(for: shown) }
        .floorAlert($alert)
        // A new search: an alert about the last one goes.
        .onChange(of: search) { alert = nil }
        .task(id: shown.request) {
            // The pages lent may be another search's, or never started.
            // Nothing for this search's own — and the request shown stays
            // the same either way, so this task is not started again.
            pages.start(search)
            await load()
        }
    }

    /// What stands in for the list while it has nothing to show: a spinner
    /// until the first page lands, an empty state if it lands empty, the
    /// failure if it fails — whose "Try again" asks for that page again.
    @ViewBuilder
    private func placeholder(for shown: SearchPages<Item>) -> some View {
        if shown.items.isEmpty {
            switch shown.status {
            case .loading: ProgressView()
            case .loaded: emptyResults
            case .failed: firstPageFailure(for: shown)
            }
        }
    }

    /// The first page's failure, in the list's place. Nothing for a next
    /// page: its alert says it.
    @ViewBuilder
    private func firstPageFailure(for shown: SearchPages<Item>) -> some View {
        if shown.request.isFirstPage, let firstPageError {
            LoadFailureView(title: String(localized: "Search failed"), error: firstPageError) {
                pages.retry(shown.request)
            }
        }
    }

    /// An empty first page: the system's "No Results" for a text, the
    /// parent's own words for a search without one.
    @ViewBuilder
    private var emptyResults: some View {
        if query.isEmpty, let emptyLabel {
            ContentUnavailableView(emptyLabel.title, systemImage: emptyLabel.systemImage)
        } else {
            ContentUnavailableView.search(text: query)
        }
    }

    // MARK: - Loading

    /// Fetches the page asked for, unless it is already on screen
    /// (`SearchPages.beginFetch`), and lands it under the others. The first
    /// page of a text waits for the typing to pause: a keystroke meanwhile is
    /// a new search, whose new request cancels the wait — so that page is
    /// never sent. Without a text nothing is being typed — a sort, filters,
    /// the tab opening — and it goes at once.
    ///
    /// Whatever comes back for a request no longer asked for — the search
    /// changed, or the answer came after a cancellation it did not heed — is
    /// dropped: no page, no failure, no alert. A late failure of an earlier
    /// sort would otherwise put its failure in the place of the list that
    /// followed.
    private func load() async {
        guard pages.beginFetch() else { return }
        let request = pages.request
        do {
            if request.isFirstPage, !query.isEmpty {
                try await Task.sleep(for: Self.debounce)
            }
            let (page, next) = try await fetch(query, request.cursor)
            pages.land(page, next: next, for: request)
        } catch {
            // Cancelled: the search changed, or the list left the screen and
            // asks again once it is back. Not a failure either way.
            guard !Task.isCancelled, request == pages.request else { return }
            pages.fail(request)
            if request.isFirstPage {
                firstPageError = error
            } else {
                alert = nextPageAlert(for: request, error: error)
            }
        }
    }

    /// "Search failed" with the error's message, for a page under those on
    /// screen: "Try again" fetches it again, the pages above it kept — and does
    /// nothing once the search has changed (`SearchPages.retry(_:)`); "Close"
    /// leaves the list as it is.
    private func nextPageAlert(for request: SearchPages<Item>.Request, error: any Error) -> FloorAlert {
        FloorAlert(
            kind: .error,
            title: String(localized: "Search failed"),
            message: error.localizedDescription,
            primary: AlertAction(label: String(localized: "Try again")) { pages.retry(request) },
            secondary: AlertAction(label: String(localized: "Close"), emphasis: .quiet)
        )
    }
}

// MARK: - Previews

/// A made-up result, to page through without a server.
nonisolated private struct PreviewResult: Identifiable {
    let id: Int
}

// A slow server with three pages of twenty: both spinners show, the one in
// the middle before the first page, the one at the bottom before the next.
#Preview("Pages") {
    @Previewable @State var pages = SearchPages<PreviewResult>()
    PagedSearchList(pages: $pages, query: "mar") { _, cursor in
        try await Task.sleep(for: .seconds(1))
        let start = cursor.flatMap { Int($0) } ?? 0
        let end = start + 20
        return ((start..<end).map { PreviewResult(id: $0) }, end < 60 ? String(end) : nil)
    } row: { (result: PreviewResult) in
        Text(verbatim: "Result \(result.id + 1)")
    }
    .ambientBackground()
}

// The first page fails: the failure stands in the list's place, and "Try
// again" fails again.
#Preview("First page fails") {
    @Previewable @State var pages = SearchPages<PreviewResult>()
    PagedSearchList(pages: $pages, query: "mar") { _, _ in
        throw AppError.network(underlying: nil)
    } row: { (result: PreviewResult) in
        Text(verbatim: "Result \(result.id + 1)")
    }
    .ambientBackground()
}

// The second page fails: scrolled to the end, the alert rises over the first,
// which stays.
#Preview("Next page fails") {
    @Previewable @State var pages = SearchPages<PreviewResult>()
    PagedSearchList(pages: $pages, query: "mar") { _, cursor in
        guard cursor == nil else { throw URLError(.notConnectedToInternet) }
        return ((0..<20).map { PreviewResult(id: $0) }, "20")
    } row: { (result: PreviewResult) in
        Text(verbatim: "Result \(result.id + 1)")
    }
    .ambientBackground()
}

#Preview("No results") {
    @Previewable @State var pages = SearchPages<PreviewResult>()
    PagedSearchList(pages: $pages, query: "zzz") { _, _ in
        ([], nil)
    } row: { (result: PreviewResult) in
        Text(verbatim: "Result \(result.id + 1)")
    }
    .ambientBackground()
}

// A sort or filters alone, without text: the parent's empty state, not "No Results".
#Preview("Empty without a text") {
    @Previewable @State var pages = SearchPages<PreviewResult>()
    PagedSearchList(
        pages: $pages, query: "", emptyLabel: (title: "Nothing matches", systemImage: "line.3.horizontal.decrease")
    ) { _, _ in ([], nil) } row: { (result: PreviewResult) in
        Text(verbatim: "Result \(result.id + 1)")
    }
    .ambientBackground()
}
