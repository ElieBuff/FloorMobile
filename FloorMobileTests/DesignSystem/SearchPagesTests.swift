//
//  SearchPagesTests.swift
//  FloorMobileTests
//

import Testing
@testable import FloorMobile

@Suite("Search pages")
struct SearchPagesTests {

    /// A made-up result: an id is all the pages look at — and a label, to
    /// tell one edited since it landed.
    nonisolated private struct Match: Identifiable {
        let id: Int
        var label = ""
    }

    private typealias Request = SearchPages<Match>.Request

    private static func matches(_ ids: ClosedRange<Int>) -> [Match] {
        ids.map { Match(id: $0) }
    }

    /// The pages of a search for "mar", nothing on screen yet.
    private static func pages(search: String = "mar") -> SearchPages<Match> {
        SearchPages(search: search)
    }

    // MARK: - Pages

    @Test("A new search asks for its first page, and is loading")
    func asksForTheFirstPage() {
        var pages = Self.pages()

        #expect(pages.request.isFirstPage)
        #expect(pages.status == .loading)
        let fetches = pages.beginFetch()
        #expect(fetches)
    }

    @Test("The next page is asked for once, from where it starts, and is not a first page")
    func nextPageAskedForOnce() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)

        pages.requestNextPage()
        // Another row near the end appears: the page is already asked for.
        pages.requestNextPage()

        #expect(pages.request == Request(search: "mar", cursor: "page-2"))
        #expect(!pages.request.isFirstPage)
        #expect(pages.status == .loading)
        let fetches = pages.beginFetch()
        #expect(fetches)
    }

    @Test("Nothing is asked for after the last page")
    func nothingAfterTheLastPage() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        pages.requestNextPage()
        // Page 2 is the last: no cursor after it.
        pages.land(Self.matches(4...6), next: nil, for: pages.request)
        let last = pages.request

        pages.requestNextPage()

        #expect(pages.request == last)
        #expect(pages.status == .loaded)
        let fetches = pages.beginFetch()
        #expect(!fetches)
    }

    @Test("A page lands once, though asked for again after it landed")
    func pageLandsOnce() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        pages.requestNextPage()
        pages.land(Self.matches(4...6), next: "page-3", for: pages.request)

        // Back on screen, the list asks again for the page it shows…
        let fetchesOnReturn = pages.beginFetch()
        #expect(!fetchesOnReturn)
        // …and a "Try again" left on screen comes after that page landed.
        pages.retry(pages.request)
        let fetchesOnRetry = pages.beginFetch()
        #expect(pages.status == .loaded)
        #expect(!fetchesOnRetry)
        #expect(pages.items.map(\.id) == [1, 2, 3, 4, 5, 6])
    }

    @Test("A client the server repeats on the next page is shown once")
    func repeatedClientShownOnce() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        pages.requestNextPage()

        // A refresh of the server's dictionary between the two pages: client 3 comes again.
        pages.land(Self.matches(3...5), next: nil, for: pages.request)

        #expect(pages.items.map(\.id) == [1, 2, 3, 4, 5])
    }

    @Test("A first page that comes back empty is told from one not back yet")
    func emptyFirstPageLands() {
        var pages = Self.pages()

        pages.land([], next: nil, for: pages.request)

        #expect(pages.items.isEmpty)
        #expect(pages.status == .loaded)
    }

    // MARK: - A new search

    @Test("A new search starts over from nothing and asks for its first page")
    func newSearchStartsOver() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        pages.requestNextPage()

        pages.start("mart")

        #expect(pages.items.isEmpty)
        #expect(pages.request == Request(search: "mart"))
        #expect(pages.status == .loading)
        let fetches = pages.beginFetch()
        #expect(fetches)
        // No cursor of the last search carries over.
        pages.requestNextPage()
        #expect(pages.request.isFirstPage)
    }

    @Test("The same search again changes nothing, and a loaded list stays loaded")
    func sameSearchChangesNothing() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        let request = pages.request

        pages.start("mar")

        #expect(pages.request == request)
        #expect(pages.items.map(\.id) == [1, 2, 3])
        #expect(pages.status == .loaded)
    }

    @Test("A page of a search left behind, coming back late, does not land")
    func latePageOfAnOldSearchIsDropped() {
        var pages = Self.pages()
        let old = pages.request

        pages.start("mart")
        pages.land(Self.matches(1...3), next: "page-2", for: old)

        #expect(pages.items.isEmpty)
        #expect(pages.status == .loading)
    }

    // MARK: - Failures and retries

    @Test("A failure stops the loading; a retry asks again for exactly that page")
    func retryAsksForTheFailedPage() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        pages.requestNextPage()
        // Page 2 fails: nothing lands.
        let failed = pages.request
        pages.fail(failed)
        #expect(pages.status == .failed)

        pages.retry(failed)

        // A new request, so the task runs again — on the same page.
        #expect(pages.request != failed)
        #expect(pages.request.cursor == failed.cursor)
        #expect(pages.status == .loading)
        let fetches = pages.beginFetch()
        #expect(fetches)
        #expect(pages.items.map(\.id) == [1, 2, 3])
    }

    @Test("A failed page fetched again as the list comes back on screen is loading again")
    func failedPageFetchedAgainIsLoading() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        pages.requestNextPage()
        let failed = pages.request
        pages.fail(failed)

        // Back on screen, the task runs again on the same request.
        let fetches = pages.beginFetch()
        #expect(fetches)

        #expect(pages.request == failed)
        #expect(pages.status == .loading)
    }

    @Test("A late failure of a request left behind changes nothing")
    func lateFailureIsDropped() {
        var pages = Self.pages()
        let old = pages.request

        pages.start("mart")
        pages.fail(old)

        #expect(pages.status == .loading)
    }

    @Test("A retry of a search or a page left behind changes nothing")
    func staleRetryChangesNothing() {
        var pages = Self.pages()
        let oldSearch = pages.request
        pages.fail(oldSearch)
        pages.start("mart")
        let current = pages.request

        pages.retry(oldSearch)
        #expect(pages.request == current)

        // A page further on is asked for since the failure.
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)
        let firstPage = pages.request
        pages.requestNextPage()
        let nextPage = pages.request
        pages.retry(firstPage)
        #expect(pages.request == nextPage)
    }

    // MARK: - Pages lent by a screen

    @Test("Pages no list has started are loading, with nothing on screen, and start with the first search")
    func pagesNeverStarted() {
        var pages = SearchPages<Match>()

        #expect(pages.items.isEmpty)
        #expect(pages.status == .loading)
        #expect(pages.request.search == nil)

        pages.start("mar")

        #expect(pages.request == Request(search: "mar"))
        let fetches = pages.beginFetch()
        #expect(fetches)
    }

    @Test("Shown for their own search, the pages are themselves")
    func shownForTheirOwnSearch() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)

        let shown = pages.started("mar")

        #expect(shown.request == pages.request)
        #expect(shown.items.map(\.id) == [1, 2, 3])
        #expect(shown.status == .loaded)
    }

    @Test("Shown for another search, the pages read as that search's from nothing, and stay as they were")
    func shownForAnotherSearch() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: "page-2", for: pages.request)

        let shown = pages.started("mart")

        // A spinner, never the other search's list.
        #expect(shown.items.isEmpty)
        #expect(shown.status == .loading)
        #expect(shown.request == Request(search: "mart"))
        // The pages lent are untouched until the list starts them.
        #expect(pages.items.map(\.id) == [1, 2, 3])
        #expect(pages.request == Request(search: "mar"))
        #expect(pages.status == .loaded)
    }

    @Test("Starting the pages asks for the request they were shown with: the list fetches once")
    func startingKeepsTheRequestShown() {
        // The list's task runs on the request shown, then starts the pages:
        // a different request after that would run it — and fetch — again.
        var neverStarted = SearchPages<Match>()
        let shownBeforeAnySearch = neverStarted.started("mar").request
        neverStarted.start("mar")
        #expect(neverStarted.request == shownBeforeAnySearch)

        var ofAnotherSearch = Self.pages()
        ofAnotherSearch.land(Self.matches(1...3), next: "page-2", for: ofAnotherSearch.request)
        ofAnotherSearch.requestNextPage()
        let shownForTheNewSearch = ofAnotherSearch.started("mart").request
        ofAnotherSearch.start("mart")
        #expect(ofAnotherSearch.request == shownForTheNewSearch)
    }

    @Test("An item edited elsewhere takes its row's place, the pages otherwise as they were")
    func editedItemIsReplaced() {
        var pages = Self.pages()
        let landed = [Match(id: 1, label: "Alice"), Match(id: 2, label: "Martin"), Match(id: 3, label: "Diego")]
        pages.land(landed, next: "page-2", for: pages.request)
        let request = pages.request

        pages.replace(Match(id: 2, label: "Martine"))

        #expect(pages.items.map(\.label) == ["Alice", "Martine", "Diego"])
        #expect(pages.request == request)
        #expect(pages.status == .loaded)
        // The next page is still where it was.
        pages.requestNextPage()
        #expect(pages.request.cursor == "page-2")
    }

    @Test("An item that is not on screen changes nothing")
    func unknownItemIsNotAdded() {
        var pages = Self.pages()
        pages.land(Self.matches(1...3), next: nil, for: pages.request)

        pages.replace(Match(id: 9, label: "Martine"))

        #expect(pages.items.map(\.id) == [1, 2, 3])
        #expect(pages.status == .loaded)
    }
}
