//
//  AppServices.swift
//  FloorMobile
//

import Foundation
import Observation
import SwiftData

/// The app's data services, built once at the composition root from the shared
/// `ModelContainer` and injected down the view tree by type (like `AppSession`).
/// Each service that writes the store is a `@ModelActor`, so it owns a private
/// context on its own off-main executor; the clients', which keeps nothing on
/// the device, takes no container. A missing injection surfaces as SwiftUI's
/// standard "no Observable object of type" runtime error — no throwaway
/// container.
///
/// With them, the one service that is not the app's data: the phone's
/// contacts (`PhoneContactService`), the phone's own unless a test or a
/// preview hands another.
@Observable
final class AppServices {
    let aiActions: AIActionService
    let agenda: AgendaService
    let clients: ClientService
    let contacts: PhoneContactService
    let setup: SetupService

    init(container: ModelContainer, contacts: PhoneContactService = .system()) {
        aiActions = AIActionService(modelContainer: container)
        agenda = AgendaService(modelContainer: container)
        clients = ClientService()
        self.contacts = contacts
        setup = SetupService(modelContainer: container)
    }
}
