//
//  ProfileDetailsSection.swift
//  FloorMobile
//

import SwiftUI
import UIKit

/// How to reach the client, on their profile, as the mockup draws it ("Fiche
/// client — Profile", "Details"): their name and "Save to phone", their
/// email, mobile, address and language, a line each, then what they agreed
/// to be reached by, a tag a channel. A value the server has not is no line.
///
/// "Save to phone" writes the client's names and phone into the phone's
/// contacts (`PhoneContactService`). The button reads where the client stands
/// there, without ever asking for the access as the page opens, and shows:
/// - "Save to phone" while that is unknown, or no contact carries the number;
/// - "Update contact on phone" for a contact with the number under another
///   name;
/// - "Already added", no longer a button, once one carries both.
/// What a touch does is the service's (`save`): this view shows what it
/// answers — the new state, the alert of a refused access, the one of a
/// write that failed. No button for a client with no phone, or no name
/// (`ClientItem.phoneContact`).
///
/// The state is the section's and not a button's own: the name and the
/// button stand side by side when they fit, one under the other when they
/// do not (`ViewThatFits`, which holds each arrangement as a view of its
/// own).
///
/// A contact changed in Contacts while the page is open is read again the
/// next time it opens. "Edit" does nothing yet: it comes back with the real
/// data (`ClientEditorView`).
///
/// Gaps to the mockup, each the app's own piece taken as it is: a line is
/// the app's `DetailRow`, its value at the body's size where the mockup
/// writes 14 pt, and the name of a value on several lines centred on them,
/// as iOS's `LabeledContent` puts it, where the mockup has it at the top
/// (the user's choice, 25/11); a consent's tag is the app's large one (34 pt, 13 pt, where
/// the mockup has 36 and 14 — the user's choice of the tag over `Pill`,
/// 22/11); the channels read as in the editor ("Messages", "LINE"); the
/// address reads as the app writes one, the postal code before the city.
struct ProfileDetailsSection: View {
    let client: ClientItem
    let contacts: PhoneContactService
    /// The page's alert: it stands over the whole screen, not over a section.
    @Binding var alert: FloorAlert?

    /// Where the client stands in the phone's contacts; `nil` while unknown.
    @State private var contactStatus: PhoneContactStatus?
    /// Whether a touch on the button is being answered.
    @State private var isSaving = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            ProfileSectionHeader(title: String(localized: "Details")) {
                Button(String(localized: "Edit")) {}
                    .buttonStyle(.glass)
                    .controlSize(.small)
                    .accessibilityLabel(String(localized: "Edit details"))
            }

            VStack(alignment: .leading, spacing: 0) {
                nameRow
                ForEach(rows, id: \.label) { row in
                    CardDivider(inset: 0)
                    DetailRow(label: row.label, value: row.value)
                        // The mockup's 14 pt over and under a value on
                        // several lines — the address —, in its 52 pt row.
                        .padding(.vertical, 14)
                        .frame(minHeight: 52)
                }
                if let optIns = client.optIns {
                    CardDivider(inset: 0)
                    contactPreferences(optIns)
                }
            }
            // The mockup's margins inside the card.
            .padding(.horizontal, AppSpacing.cardInset)
            .padding(.top, 4)
            .padding(.bottom, 18)
            .cardStyle()
        }
        .task(id: client.phoneContact) {
            guard let contact = client.phoneContact else { return }
            // A read that fails says nothing as the page opens: the button
            // stays "Save to phone", and a touch on it says what fails.
            contactStatus = try? await contacts.status(of: contact)
        }
    }

    // MARK: - Name and contact

    /// The client's name, and the contacts' button when there is one to
    /// save: side by side, or the button under the name when they do not fit
    /// — a long name, "Update contact on phone".
    private var nameRow: some View {
        // A client's name, as a list row writes it.
        let name = Text(client.displayLabel)
            .appFont(.rowTitle)
            .foregroundStyle(Color(.Base.ink))
        return Group {
            if client.phoneContact == nil {
                name
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        name
                        Spacer(minLength: 0)
                        contactButton
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        name
                        contactButton
                    }
                    .padding(.vertical, 12)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
    }

    /// "Save to phone", "Update contact on phone", or "Already added" once
    /// the phone has the client. iOS's prominent button, in the app's ink.
    @ViewBuilder
    private var contactButton: some View {
        if contactStatus == .saved {
            Label {
                Text("Already added")
            } icon: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color(.Status.Fill.success))
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Color(.OnSurface.textSecondary))
        } else {
            Button(action: saveToPhone) {
                Label(
                    contactStatus == nil || contactStatus == .absent
                        ? String(localized: "Save to phone")
                        : String(localized: "Update contact on phone"),
                    systemImage: "person.crop.circle.badge.plus"
                )
                .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(Color(.Base.ink))
            .disabled(isSaving)
        }
    }

    /// A touch on the button: the service says where the client now stands,
    /// or nothing when the access is refused — only Settings changes that.
    private func saveToPhone() {
        guard let contact = client.phoneContact, !isSaving else { return }
        isSaving = true
        let contacts = contacts
        let shown = contactStatus

        Task {
            defer { isSaving = false }
            do {
                if let status = try await contacts.save(contact, shown: shown) {
                    contactStatus = status
                } else {
                    alert = FloorAlert(
                        kind: .warning,
                        title: String(localized: "Contacts access is off"),
                        message: String(localized: "Allow access to Contacts in Settings to save this client to your phone."),
                        primary: AlertAction(label: String(localized: "Open Settings")) {
                            if let settings = URL(string: UIApplication.openSettingsURLString) {
                                openURL(settings)
                            }
                        },
                        secondary: AlertAction(label: String(localized: "Close"), emphasis: .quiet)
                    )
                }
            } catch {
                alert = FloorAlert(
                    kind: .error,
                    title: String(localized: "Contact not saved"),
                    message: error.localizedDescription,
                    primary: AlertAction(label: String(localized: "Try again")) { saveToPhone() },
                    secondary: AlertAction(label: String(localized: "Close"), emphasis: .quiet)
                )
            }
        }
    }

    // MARK: - Lines

    /// The lines the client has a value for, in the mockup's order.
    private var rows: [(label: String, value: String)] {
        [
            (String(localized: "Email"), client.primaryEmail?.trimmedNonBlank),
            (String(localized: "Mobile"), client.primaryPhone?.trimmedNonBlank),
            (String(localized: "Home address"), client.address?.lines.joined(separator: "\n").trimmedNonBlank),
            (String(localized: "Language"), client.languageName),
        ].compactMap { label, value in
            value.map { (label: label, value: $0) }
        }
    }

    // MARK: - Contact preferences

    /// What the client agreed to be reached by: every channel, as a tag.
    private func contactPreferences(_ optIns: ClientItem.OptIns) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FieldLabel(String(localized: "Contact preferences"))
            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(ClientItem.OptIns.Channel.allCases, id: \.self) { channel in
                    consentTag(channel, agreed: optIns[channel: channel])
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(channel.label), \(optIns.answer(for: channel))")
                }
            }
        }
        .padding(.top, 16)
    }

    /// A channel as a tag, as the mockup draws it: agreed, on a faint fill
    /// with a green dot before its name; not agreed, in a dashed outline.
    /// A tag and not a `Pill`: it only shows — a consent changes in "Edit".
    private func consentTag(_ channel: ClientItem.OptIns.Channel, agreed: Bool) -> some View {
        HStack(spacing: 8) {
            if agreed {
                Circle()
                    .fill(Color(.Status.Fill.success))
                    .frame(width: 6, height: 6)
            }
            Text(channel.label)
        }
        .tagStyle(
            .large,
            background: agreed ? Color(.OnSurface.surfaceFaint) : .clear,
            foreground: Color(agreed ? .OnSurface.textPrimary : .OnSurface.textSecondary),
            border: agreed ? nil : .dashed()
        )
    }
}

// MARK: - Previews

// The mockup's client, then one with a name too long for the button's side
// and no consents on file. The contacts are a preview's: no access.
#Preview("Details") {
    @Previewable @State var alert: FloorAlert?

    ScrollView {
        VStack(spacing: 0) {
            ProfileDetailsSection(client: ClientProfileSample.client, contacts: .preview, alert: $alert)
            ProfileDetailsSection(
                client: ClientItem(
                    id: "2", firstName: "Alexandra", lastName: "Montgomery-Fitzgerald",
                    primaryPhone: "+44 7700 900322", salutation: "misses"
                ),
                contacts: .preview, alert: $alert
            )
        }
        .padding(.horizontal, AppSpacing.screenInset)
    }
    .ambientBackground()
    .floorAlert($alert)
}
