//
//  ProfileSectionHeader.swift
//  FloorMobile
//

import SwiftUI

/// The title row of a section of a client's profile, as the mockup draws it
/// ("Fiche client — Profile"): the section's name, and what it offers on the
/// right — "Edit", "Add" —, in a 44 pt row, 18 pt under what comes before.
///
/// The profile's own, not the design system's `SectionHeader`: that one
/// writes in white, for the home's background, a size smaller; this page is
/// on the ivory one, in ink.
///
/// ```swift
/// ProfileSectionHeader(title: String(localized: "Details")) {
///     Button(String(localized: "Edit")) { … }
/// }
/// ProfileSectionHeader(
///     title: String(localized: "Notes"), addLabel: String(localized: "Add a note")
/// )
/// ```
struct ProfileSectionHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color(.Base.ink))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 12)
            trailing()
        }
        // The mockup's row: Apple's tap target, for the button it holds.
        .frame(minHeight: 44)
        // The mockup's margins: beside the row, above it, under it.
        .padding(.horizontal, 4)
        .padding(.top, 18)
        .padding(.bottom, 2)
    }
}

extension ProfileSectionHeader where Trailing == ProfileSectionAddButton {
    /// A title with "Add" on the right, read `addLabel` by VoiceOver ("Add a
    /// note").
    init(title: String, addLabel: String) {
        self.title = title
        self.trailing = { ProfileSectionAddButton(accessibilityLabel: addLabel) }
    }
}

/// "Add" at the end of a section's title: a plus before the word, in the
/// app's medium tag on white (`.tagStyle(.medium)`, 26 pt high where the
/// mockup's capsule has 30), in the row's 44 pt for the touch. No action
/// yet: adding a preference or a note has its own plan.
///
/// Built by the header alone (`ProfileSectionHeader.init(title:addLabel:)`);
/// a type of its own for that initializer to name.
struct ProfileSectionAddButton: View {
    /// What VoiceOver reads: "Add" alone does not say what.
    let accessibilityLabel: String

    var body: some View {
        Button {} label: {
            ProfileSectionAddLabel()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// What "Add" looks like: a plus before the word, in the app's medium tag on
/// white, in the row's 44 pt for the touch. Drawn here once, for the header's
/// button (`ProfileSectionAddButton`) and for a section that puts its own
/// control in the header — a menu of what to add (`WishesSection`).
struct ProfileSectionAddLabel: View {
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "plus")
            Text("Add")
        }
        .tagStyle(.medium, background: Color(.Base.paper), foreground: Color(.Base.ink))
        .frame(minHeight: 44)
        .contentShape(.rect)
    }
}

// MARK: - Previews

#Preview("Edit, Add") {
    VStack(spacing: 0) {
        ProfileSectionHeader(title: "Details") {
            Button {} label: {
                Text(verbatim: "Edit")
            }
            .buttonStyle(.glass)
            .controlSize(.small)
        }
        ProfileSectionHeader(title: "Preferences", addLabel: "Add a preference")
        ProfileSectionHeader(title: "Notes", addLabel: "Add a note")
    }
    .padding(.horizontal, AppSpacing.screenInset)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .ambientBackground()
}
