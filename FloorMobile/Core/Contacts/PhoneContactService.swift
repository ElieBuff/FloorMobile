//
//  PhoneContactService.swift
//  FloorMobile
//

import Contacts
import Foundation

/// The phone's contacts, for what the app does with them: saying whether a
/// person is there, and writing them ("Save to phone", on a client's
/// profile).
///
/// A struct of closures, as `AuthClient`: the phone's own (`system()`), a
/// test's in one line each. What a touch does is written here, on top of
/// them (`save`), and not in the view: tested without a phone.
///
/// A contact is found by its number alone (`PhoneContact.status`). With a
/// limited access (iOS 18) the app only sees the contacts the user opened to
/// it and those it made: a person already in the phone, but not opened to
/// the app, reads as absent, and saving them makes a second contact. Not
/// handled; Apple's way to it is ContactsUI's `ContactAccessButton`, which
/// offers to open the contact matching a search.
nonisolated struct PhoneContactService: Sendable {
    /// Whether the app may read and write the phone's contacts.
    enum Access: Sendable {
        /// Never asked: iOS will ask on the first request.
        case undetermined
        case granted
        /// Refused, or not allowed on this phone: only Settings changes it.
        case denied
    }

    /// The access as it stands, without asking.
    var access: @Sendable () -> Access
    /// iOS's own request; whether it was granted.
    var requestAccess: @Sendable () async -> Bool
    /// The contacts that carry the person's number.
    var matches: @Sendable (PhoneContact) async throws -> [PhoneContact.Match]
    var add: @Sendable (PhoneContact) async throws -> Void
    /// Rewrites the name of the contact of that identifier.
    var update: @Sendable (_ id: String, PhoneContact) async throws -> Void

    /// Where the person stands in the phone's contacts; `nil` while the app
    /// has no access to them. Never asks for it: a page that opens asks
    /// nothing.
    func status(of contact: PhoneContact) async throws -> PhoneContactStatus? {
        guard access() == .granted else { return nil }
        return contact.status(among: try await matches(contact))
    }

    /// What a touch on "Save to phone" does, given what the button showed
    /// (`shown`): asks for the access if it never was — when it is needed,
    /// as Apple asks —, then adds the person when no contact carries their
    /// number. A contact that carries it under another name is first said —
    /// the button turns to "Update contact on phone", nothing is written —,
    /// and rewritten on the next touch.
    ///
    /// `nil` when the access is refused: a state, not an error, as a refused
    /// microphone is (`SpeechTranscription`).
    func save(_ contact: PhoneContact, shown: PhoneContactStatus?) async throws -> PhoneContactStatus? {
        guard await hasAccess() else { return nil }
        let found = contact.status(among: try await matches(contact))
        switch found {
        case .absent:
            try await add(contact)
            return .saved
        case .saved:
            return .saved
        case .outdated(let id):
            guard shown == found else { return found }
            try await update(id, contact)
            return .saved
        }
    }

    /// Whether the app has the access, asking iOS for it the first time.
    private func hasAccess() async -> Bool {
        switch access() {
        case .granted: true
        case .denied: false
        case .undetermined: await requestAccess()
        }
    }

    // MARK: - The phone's, a preview's

    /// The phone's own contacts. Built once, by `AppServices`.
    static func system() -> PhoneContactService {
        let store = SystemContacts()
        return PhoneContactService(
            access: {
                switch CNContactStore.authorizationStatus(for: .contacts) {
                case .notDetermined: .undetermined
                // Limited (iOS 18): the contacts the user opened to the app,
                // and those the app made.
                case .authorized, .limited: .granted
                case .denied, .restricted: .denied
                @unknown default: .denied
                }
            },
            requestAccess: { await store.requestAccess() },
            matches: { try await store.matches($0) },
            add: { try await store.add($0) },
            update: { try await store.update($0, with: $1) }
        )
    }

    /// For previews: no access, nothing read, nothing written.
    static let preview = PhoneContactService(
        access: { .denied },
        requestAccess: { false },
        matches: { _ in [] },
        add: { _ in },
        update: { _, _ in }
    )
}

/// iOS's contact store, off the main actor: it is not `Sendable`, and its
/// reads and writes block. Its errors leave as `AppError.storage`, so a view
/// only ever shows an `AppError`.
private actor SystemContacts {
    private let store = CNContactStore()

    /// What is read of a contact: its name, to compare and to rewrite.
    /// Computed: iOS's key type is not `Sendable`, so no constant shared
    /// between threads holds it.
    private var nameKeys: [CNKeyDescriptor] {
        [CNContactGivenNameKey, CNContactFamilyNameKey] as [CNKeyDescriptor]
    }

    /// iOS's request, by its completion handler — called on any queue —
    /// rather than its async form: the store never leaves this actor.
    func requestAccess() async -> Bool {
        await withCheckedContinuation { continuation in
            store.requestAccess(for: .contacts) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    /// The contacts that carry the person's number, by iOS's own predicate:
    /// it matches a number with or without its country code.
    func matches(_ contact: PhoneContact) throws -> [PhoneContact.Match] {
        let predicate = CNContact.predicateForContacts(matching: CNPhoneNumber(stringValue: contact.phone))
        do {
            return try store.unifiedContacts(matching: predicate, keysToFetch: nameKeys).map { found in
                PhoneContact.Match(id: found.identifier, firstName: found.givenName, lastName: found.familyName)
            }
        } catch {
            throw AppError.storage(underlying: error)
        }
    }

    /// A new contact: the person's name, and their number as a mobile's.
    func add(_ contact: PhoneContact) throws {
        let new = CNMutableContact()
        new.givenName = contact.firstName ?? ""
        new.familyName = contact.lastName ?? ""
        new.phoneNumbers = [
            CNLabeledValue(label: CNLabelPhoneNumberMobile, value: CNPhoneNumber(stringValue: contact.phone)),
        ]
        let request = CNSaveRequest()
        request.add(new, toContainerWithIdentifier: nil)
        try execute(request)
    }

    /// Rewrites the contact's name, and nothing else of it: its numbers stay
    /// as the phone has them.
    func update(_ id: String, with contact: PhoneContact) throws {
        let existing: CNContact
        do {
            existing = try store.unifiedContact(withIdentifier: id, keysToFetch: nameKeys)
        } catch {
            throw AppError.storage(underlying: error)
        }
        guard let edited = existing.mutableCopy() as? CNMutableContact else {
            throw AppError.storage(underlying: nil)
        }
        edited.givenName = contact.firstName ?? ""
        edited.familyName = contact.lastName ?? ""
        let request = CNSaveRequest()
        request.update(edited)
        try execute(request)
    }

    private func execute(_ request: CNSaveRequest) throws {
        do {
            try store.execute(request)
        } catch {
            throw AppError.storage(underlying: error)
        }
    }
}
