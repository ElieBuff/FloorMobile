//
//  ClientsRoute.swift
//  FloorMobile
//

import Foundation

/// The screens the Clients tab can push. Navigation is value-based: a row
/// pushes one of these, and the Clients `NavigationStack` maps it to a view in
/// its `navigationDestination(for: ClientsRoute.self)` (`ClientsView`, which
/// a profile tells of its saved edits).
///
/// A route carries identifiers — never a model object — so it survives a
/// relaunch, a sync or a search that moves on, and stays `Codable` for state
/// restoration and deep links, like `HomeRoute`. The one exception is a value
/// to show while waiting, optional, which the screen never relies on.
nonisolated enum ClientsRoute: Hashable, Codable {
    /// A client's profile, by the server's id: any client of the brand.
    /// `clientCard` is the row the list showed, for the profile to show until
    /// the client's details replace it; a deep link has none. While the
    /// profile is on made-up data (`ClientProfileView`), only its name is
    /// shown.
    case profile(id: String, clientCard: ClientItem? = nil)
}
