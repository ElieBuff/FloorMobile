//
//  ClientFilterDraft.swift
//  FloorMobile
//

import Foundation

/// What the associate composes in "Sort & filter" (`ClientSortFilterView`),
/// and what "Your description" (`ClientFiltersDescriptionSheet`) reads a
/// sentence on: one type, two drafts that never meet.
///
/// - "Sort & filter"'s holds `options` — the sort and the filters picked: the
///   tenant's values and the pills Tolby understood — and the sentence in its
///   field (`text`). Made from the list's options (`ClientSearchOptions`)
///   when the screen opens; "Show" writes `options` back, and the rest goes
///   with the screen. Its pills come from "Your description"'s "Apply"
///   (`apply`); nothing of a reading — `pendingText`, `lastFetched`,
///   `notUnderstood`, `failure` — is ever set in it.
/// - "Your description"'s is made of the sentence alone, which its arrow
///   hands it, and is where the sentence is read
///   (`ClientFilterEditor.readSentence`): the text sent and waiting, then its
///   answer — its filters as this draft's pills, what it left uncovered — or
///   what failed. It holds no value picked, and nothing is taken off it.
///
/// The sentence's state beside `options` rather than in
/// `ClientSearchOptions`: that is what a search asks the server, and the list
/// starts its search over whenever it changes.
nonisolated struct ClientFilterDraft: Equatable, Sendable {
    /// The longest sentence `client/text-filters` takes, in characters
    /// (`clientTextFiltersRequestSchema`, 500 once trimmed): the field stops
    /// there, and so does its dictation (`ClientVoiceSearchSheet`).
    static let maximumTextLength = 500

    /// The sort and the filters picked, as `client/search` takes them: the
    /// sort through `ClientSearchOptions.pick`, the filters in one list — the
    /// tenant's values picked (`.value`) and the pills Tolby understood
    /// (`.filter`).
    var options = ClientSearchOptions()
    /// The sentence: the clients wanted, in the associate's words — typed or
    /// dictated, cut at `maximumTextLength`.
    var text = "" {
        didSet {
            if text.count > Self.maximumTextLength {
                text = String(text.prefix(Self.maximumTextLength))
            }
        }
    }
    /// A reading's: the text sent, trimmed, waiting for the server's answer;
    /// `nil` the rest of the time.
    var pendingText: String?
    /// A reading's: the sentence this draft's pills came from, once its
    /// answer is in — it is not sent again.
    var lastFetched: String?
    /// A reading's: what the sentence read left uncovered.
    var notUnderstood: [String] = []
    /// A reading's: why the last request for the sentence's filters failed,
    /// until the next one.
    var failure: String?

    /// Whether there is anything for "Clear" to take away: a sort picked, or
    /// filters — values picked, Tolby's pills.
    var canClear: Bool {
        options != ClientSearchOptions()
    }

    /// Puts the server's default sort back and takes off every filter, a value
    /// picked or one of Tolby's pills. The field stays.
    mutating func clear() {
        options = ClientSearchOptions()
    }

    // MARK: - Values

    /// Whether `value` is among the filter values picked.
    func isPicked(_ value: ClientFilterValue) -> Bool {
        options.filters.contains { $0.ref == value.ref }
    }

    /// The day picked for `value` — "Since a date" —, or `nil` while it is
    /// not picked or asks for no day.
    func day(pickedFor value: ClientFilterValue) -> Date? {
        guard let parameter = value.dateParameter,
              case .value(_, let parameters)? = options.filters.first(where: { $0.ref == value.ref }),
              let text = parameters[parameter.name]
        else { return nil }
        return Date(calendarDay: text)
    }

    /// Picks `value` of `filter`, with what the associate filled in for its
    /// parameters (`[name: text]`: the day of "Since a date"). A filter that
    /// takes one value (`single`) lets go of the one it had — the design's
    /// rule: picking "Since a date" deselects "Last 3 months". A value already
    /// picked takes the new parameters, never a second entry.
    mutating func pick(_ value: ClientFilterValue, of filter: ClientFilter, parameters: [String: String] = [:]) {
        if filter.selection == .single {
            let siblings = Set(filter.values.map(\.ref))
            options.filters.removeAll { $0.ref.map(siblings.contains) == true }
        } else {
            options.filters.removeAll { $0.ref == value.ref }
        }
        options.filters.append(.value(ref: value.ref, parameters: parameters))
    }

    /// Picks the value `ref` with `day`, the day the calendar confirmed for
    /// it — "Since a date" —, its filter found among the tenant's, `offered`,
    /// at that moment. Nothing changes for a ref no longer offered — the
    /// filters reloaded while the calendar was open — or for a value that
    /// asks for no day.
    mutating func pick(_ day: Date, forValue ref: String, in offered: [ClientFilter]) {
        guard let filter = ClientFilter.offering(ref, in: offered),
              let value = filter.values.first(where: { $0.ref == ref }),
              let parameter = value.dateParameter
        else { return }
        pick(value, of: filter, parameters: [parameter.name: day.calendarDay()])
    }

    /// Lets go of `value`.
    mutating func unpick(_ value: ClientFilterValue) {
        options.filters.removeAll { $0.ref == value.ref }
    }

    /// Whether a touch on `value` must ask for its day first — "Since a
    /// date", not picked yet: the calendar picks it
    /// (`pick(_:forValue:in:)`).
    func needsDay(for value: ClientFilterValue) -> Bool {
        value.dateParameter != nil && !isPicked(value)
    }

    /// A touch on `value` of `filter`: lets go of it when it is picked, picks
    /// it otherwise (`pick(_:of:parameters:)`). Never picks a value that asks
    /// for a day (`needsDay`): without its day, the search would refuse it
    /// (400 `invalid_params`).
    mutating func toggle(_ value: ClientFilterValue, of filter: ClientFilter) {
        if isPicked(value) {
            unpick(value)
        } else if !needsDay(for: value) {
            pick(value, of: filter)
        }
    }

    /// How many of `filter`'s values are picked: its "2 selected". A
    /// sentence's pills are no value of a filter, and are not counted.
    func pickedCount(in filter: ClientFilter) -> Int {
        filter.values.count(where: isPicked)
    }

    // MARK: - Pills

    /// The pills, in their order: the filters Tolby understood — in "Sort &
    /// filter", those "Apply" handed it, beside the values picked; in "Your
    /// description", those of the sentence read.
    var textFilters: [ClientTextFilter] {
        options.filters.compactMap(\.textFilter)
    }

    /// Lets go of the pill `filter`, by its `id` — two pills may read alike.
    mutating func remove(_ filter: ClientTextFilter) {
        options.filters.removeAll { $0.textFilter?.id == filter.id }
    }

    /// What "Apply" of "Your description" does to "Sort & filter"'s draft:
    /// adds the filters Tolby `understood` after what is already there, in
    /// the answer's order — the values picked and the sort stay —, and
    /// empties the field, whatever was understood (decision of 18/11): the
    /// sentence has been read. A second description adds to the first's
    /// pills.
    ///
    /// A filter whose condition a pill already carries is not added twice —
    /// checked against the pills as they grow, so two of one answer with the
    /// same condition make one pill. By its condition, compared whole: a
    /// filter's `id` is new at each reading, and its label is the language
    /// model's wording. Two conditions that mean the same but are written
    /// differently both stay: the same clients, and a cross takes one off.
    ///
    /// Nothing of the reading comes with them — what was not understood,
    /// the sentence the pills came from: that stays "Your description"'s.
    /// Nor is there a ceiling here: past the server's 20 filters, values and
    /// pills together, the count and the search fail (400) until some are
    /// taken off — too rare to be worth the code.
    mutating func apply(_ understood: [ClientTextFilter]) {
        for filter in understood where !textFilters.contains(where: { $0.condition == filter.condition }) {
            options.filters.append(.filter(filter))
        }
        text = ""
    }

    // MARK: - Sentence

    /// Whether a text is waiting for the server's answer.
    var hasPendingText: Bool {
        pendingText != nil
    }

    /// Whether the text can be sent: words — spaces and line breaks alone are
    /// none —, other than those the pills came from, and no other text waiting
    /// for its answer.
    var canSend: Bool {
        let words = trimmedText
        return !hasPendingText && !words.isEmpty && words != lastFetched
    }

    /// Sends the text, trimmed, the last failure dropped.
    mutating func send() {
        failure = nil
        pendingText = trimmedText
    }

    /// Takes the answer for the sentence sent: its filters as this draft's
    /// pills — a reading's draft holds no other filter —, and what no filter
    /// covers. The same words are then not sent again.
    mutating func receive(_ answer: ClientTextFilters) {
        options.filters = answer.filters.map(ClientFilterChoice.filter)
        notUnderstood = answer.notUnderstood
        lastFetched = pendingText
        pendingText = nil
    }

    /// Ends the request for the sentence sent on `failure`: the pills stay as
    /// they were, and the sentence can be sent again.
    mutating func fail(_ failure: String) {
        self.failure = failure
        pendingText = nil
    }

    /// Whether the last sentence read left anything to show: filters it
    /// described, or parts no filter covers. "Your description" draws Tolby's
    /// card on it (`ClientFiltersDescriptionSheet`) — no card before the
    /// sentence is sent, nor for an answer with neither.
    var hasAnswer: Bool {
        !textFilters.isEmpty || !notUnderstood.isEmpty
    }

    /// The text as it is sent: trimmed.
    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
