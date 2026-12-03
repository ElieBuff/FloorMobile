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
/// sections take plain values, so the day the real data comes back — the
/// summary's next step, their actions' counts — the page
/// changes and this file goes, nothing else.
enum ClientProfileSample {
    /// The messages the client sent that no one has read.
    static let unreadMessages = 1
    /// The tasks open about the client.
    static let openTasks = 2

    // MARK: - Details

    /// The client as the server would give them (`ClientItem`), for the
    /// previews: the page itself reads the row the list showed.
    static let client = ClientItem(
        id: "sample",
        externalId: "1000133341",
        firstName: "Diego",
        lastName: "Ramos",
        segment: "Connoisseur",
        storeName: "Regent Street",
        salesAssociateName: "Max Lenval",
        primaryEmail: "diego.ramos@email.com",
        primaryPhone: "+44 7700 900321",
        salutation: "mister",
        address: ClientItem.Address(
            street: "37 Highbury Fields", postalCode: "N5 1QX", city: "London", country: "GB"
        ),
        preferredLanguage: "es",
        optIns: ClientItem.OptIns(email: true, directMessage: true, call: false, wechat: false, line: false),
        statuses: ["recent"]
    )

    // MARK: - AI summary

    /// The next step under the summary, the mockup's first, written in the
    /// app (the user's decision, 30/11).
    static let summaryAction = ProfileSummarySection.Action(
        symbol: "bag", title: "1 black Harrington in 48 in stock", detail: "Regent Street · Tell Diego"
    )
}
