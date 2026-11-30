//
//  ClientProfileSample.swift
//  FloorMobile
//

import Foundation

/// The made-up client the profile shows while it is built from the mockups,
/// section by section (the user's decision, 22/11): Diego Ramos, as the
/// mockups write him ("Fiche client — Profile"), whoever was opened.
///
/// In one place, and read by the page alone (`ClientProfileView`): the
/// sections take plain values, and "To complete" what a made-up profile has
/// not completed (`profile`), so the day the real data comes back — the
/// client's details and lists, their summary, their timeline
/// (`ClientProfile`) — the page changes and this file goes, nothing else.
enum ClientProfileSample {
    /// As the profile writes a name: the first name, then the last in capitals.
    static let name = "Diego RAMOS"
    /// The client's store, then their advisor.
    static let storeLine = "Regent Street · Advisor Max Lenval"
    /// The client's segment, in the mockup's colours — a segment as the
    /// brand's are (`ClientSegment`), never stored: the header draws its tag
    /// as a list row does.
    static let segment = ClientSegment(
        code: "Connoisseur", backgroundColorHex: "#1454603D", textColorHex: "#123F48", rank: 0
    )
    /// Whether the client is among the associate's recent ones.
    static let isRecent = true
    /// The brand's own number for the client, shown and copied as it is.
    static let clientNumber = "1000133341"
    /// The messages the client sent that no one has read.
    static let unreadMessages = 1
    /// The tasks open about the client.
    static let openTasks = 2

    // MARK: - Details

    /// The client as the server would give them (`ClientItem`): what the
    /// details read, and what "Save to phone" writes.
    static let client = ClientItem(
        id: "sample",
        firstName: "Diego",
        lastName: "Ramos",
        primaryEmail: "diego.ramos@email.com",
        primaryPhone: "+44 7700 900321",
        salutation: "mister",
        address: ClientItem.Address(
            street: "37 Highbury Fields", postalCode: "N5 1QX", city: "London", country: "GB"
        ),
        preferredLanguage: "es",
        optIns: ClientItem.OptIns(email: true, directMessage: true, call: false, wechat: false, line: false)
    )

    // MARK: - AI summary

    /// What Tolby's intelligence says of the client, the mockup's words.
    static let summary = "Bought the Kensington trench on 2 June, 48 regular. "
        + "Asked last night whether the Harrington comes in black, size 48."
    /// The next steps it offers.
    static let summaryActions = [
        ProfileSummarySection.Action(
            symbol: "bag", title: "1 black Harrington in 48 in stock", detail: "Regent Street · Tell Diego"
        ),
        ProfileSummarySection.Action(
            symbol: "bubble.left", title: "Answer Diego", detail: "Next step · he asked last night"
        ),
    ]

    // MARK: - To complete

    /// The client's profile as the page will hold it, read for what it has
    /// not completed: the card, and both lists arrived empty — the mockup's
    /// client has nothing on them, so "To complete" offers both.
    static let profile = ClientProfile(
        clientID: client.id,
        details: .loaded(ClientProfile.Details(
            client: client, preferences: [], sizes: [], dates: [], household: [],
            wishlist: ClientWishlist(items: []), waitlist: ClientWaitlist(items: [])
        ))
    )

    // MARK: - Preferences

    /// What the client said they like.
    static let statedPreferences = ["Jacket 48", "Trench 48 regular"]
    /// What Tolby's intelligence worked out.
    static let workedOutPreferences = ["Trench coats", "Outerwear"]

    // MARK: - Notes

    /// The client's two latest notes.
    static let notes = [
        ProfileNotesSection.Note(
            text: "Took the Kensington in honey, 48 regular, no alterations. "
                + "Looked at the Harrington in black, size 48, will think about it.",
            detail: "Appointment · Tue 2 Jun · 12:30 · Kensington trench · 48 regular"
        ),
        ProfileNotesSection.Note(
            text: "Asked about the Kensington trench in honey, 48 regular; wanted to wait for spring.",
            detail: "12 Jan 2026 · Regent Street · Max Lenval"
        ),
    ]
    /// How many notes the client has in all.
    static let notesTotal = 3
}
