//
//  PhoneContactServiceTests.swift
//  FloorMobileTests
//

import Testing
@testable import FloorMobile

/// What reading a person's place in the phone's contacts and a touch on
/// "Save to phone" do (`PhoneContactService.status`, `.save`), over a fake
/// phone that notes what it is asked: no contact store, no permission
/// prompt. The phone's own (`PhoneContactService.system()`) is checked on a
/// device.
@Suite("Phone contact service")
struct PhoneContactServiceTests {

    private static let diego = PhoneContact(firstName: "Diego", lastName: "Ramos", phone: "+44 7700 900321")
    /// The phone's contact with Diego's number and name.
    private static let saved = PhoneContact.Match(id: "1", firstName: "Diego", lastName: "Ramos")
    /// The phone's contact with Diego's number under another name.
    private static let renamed = PhoneContact.Match(id: "7", firstName: "Maria", lastName: "Ramos")

    /// What the fake phone was asked to do.
    private actor Phone {
        /// How many times the access was asked for.
        private(set) var requests = 0
        private(set) var added: [PhoneContact] = []
        /// The identifiers of the contacts rewritten.
        private(set) var updated: [String] = []

        func request() { requests += 1 }
        func add(_ contact: PhoneContact) { added.append(contact) }
        func update(_ id: String) { updated.append(id) }
    }

    /// The service over the fake phone: the access as it stands, whether a
    /// request is granted, the contacts that carry the number, whether a
    /// write fails.
    private static func service(
        access: PhoneContactService.Access,
        grants: Bool = true,
        matches: [PhoneContact.Match] = [],
        failing: Bool = false,
        phone: Phone
    ) -> PhoneContactService {
        PhoneContactService(
            access: { access },
            requestAccess: {
                await phone.request()
                return grants
            },
            matches: { _ in matches },
            add: { contact in
                if failing { throw AppError.storage(underlying: nil) }
                await phone.add(contact)
            },
            update: { id, _ in
                if failing { throw AppError.storage(underlying: nil) }
                await phone.update(id)
            }
        )
    }

    // MARK: - Status

    @Test("Without the access, a status is unknown and nothing asks for it", arguments: [
        PhoneContactService.Access.undetermined, .denied,
    ])
    func statusWithoutAccess(access: PhoneContactService.Access) async throws {
        let phone = Phone()
        let service = Self.service(access: access, matches: [Self.saved], phone: phone)

        #expect(try await service.status(of: Self.diego) == nil)
        #expect(await phone.requests == 0)
    }

    @Test("With the access, a status is the rule's answer on the contacts that carry the number")
    func statusWithAccess() async throws {
        let phone = Phone()

        #expect(try await Self.service(access: .granted, phone: phone).status(of: Self.diego) == .absent)
        #expect(
            try await Self.service(access: .granted, matches: [Self.saved], phone: phone)
                .status(of: Self.diego) == .saved
        )
        #expect(
            try await Self.service(access: .granted, matches: [Self.renamed], phone: phone)
                .status(of: Self.diego) == .outdated(id: "7")
        )
    }

    // MARK: - Save

    @Test("A request refused: no status, nothing written")
    func saveRefusedOnRequest() async throws {
        let phone = Phone()
        let service = Self.service(access: .undetermined, grants: false, phone: phone)

        #expect(try await service.save(Self.diego, shown: nil) == nil)
        #expect(await phone.requests == 1)
        #expect(await phone.added.isEmpty)
    }

    @Test("An access already refused: no status, no request, nothing written")
    func saveAlreadyRefused() async throws {
        let phone = Phone()
        let service = Self.service(access: .denied, phone: phone)

        #expect(try await service.save(Self.diego, shown: nil) == nil)
        #expect(await phone.requests == 0)
        #expect(await phone.added.isEmpty)
    }

    @Test("A request granted and no contact with the number: the person is added")
    func saveAddsAnAbsentPerson() async throws {
        let phone = Phone()
        let service = Self.service(access: .undetermined, phone: phone)

        #expect(try await service.save(Self.diego, shown: nil) == .saved)
        #expect(await phone.requests == 1)
        #expect(await phone.added == [Self.diego])
    }

    @Test("A contact already there under the name: saved, nothing written")
    func saveLeavesASavedPerson() async throws {
        let phone = Phone()
        let service = Self.service(access: .granted, matches: [Self.saved], phone: phone)

        #expect(try await service.save(Self.diego, shown: .absent) == .saved)
        #expect(await phone.added.isEmpty)
        #expect(await phone.updated.isEmpty)
    }

    @Test("The number under another name, not said yet: said first, nothing written")
    func saveSaysAnOutdatedContactFirst() async throws {
        let phone = Phone()
        let service = Self.service(access: .granted, matches: [Self.renamed], phone: phone)

        #expect(try await service.save(Self.diego, shown: nil) == .outdated(id: "7"))
        #expect(await phone.added.isEmpty)
        #expect(await phone.updated.isEmpty)
    }

    @Test("The number under another name, already said: that contact is rewritten")
    func saveUpdatesAnOutdatedContactOnceSaid() async throws {
        let phone = Phone()
        let service = Self.service(access: .granted, matches: [Self.renamed], phone: phone)

        #expect(try await service.save(Self.diego, shown: .outdated(id: "7")) == .saved)
        #expect(await phone.updated == ["7"])
        #expect(await phone.added.isEmpty)
    }

    @Test("A write that fails leaves as the app's error")
    func saveFailureIsAnAppError() async {
        let phone = Phone()
        let service = Self.service(access: .granted, failing: true, phone: phone)

        await #expect(throws: AppError.self) {
            try await service.save(Self.diego, shown: nil)
        }
    }
}
