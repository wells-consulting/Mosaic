//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A list row that does something when tapped, without leaving the page.
@available(*, deprecated, message: "Use SettingsAction instead.")
public struct SettingsListActionRow: View {

    // MARK: - Tone

    /// How the title reads.
    public enum Tone: Sendable {

        /// The ordinary title color.
        case normal

        /// The accent color, for the one action a page exists to run.
        case prominent

        /// The system red, for an action that removes something.
        case destructive
    }

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let detail: String?
    private let tone: Tone
    private let isSelected: Bool
    private let showsChevron: Bool
    private let showsProgress: Bool
    private let isEnabled: Bool
    private let action: () -> Void

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - detail: The row's current state, trailing.
    ///   - tone: How the title reads.
    ///   - isSelected: On a page where the row picks one of a list, the
    ///     current pick, with a checkmark trailing.
    ///   - showsChevron: The row opens something, even though it isn't a
    ///     navigation push (a sheet, a picker).
    ///   - showsProgress: A spinner in place of the detail, for work running now.
    ///   - isEnabled: Whether the row runs its action.
    ///   - action: What the row runs when tapped.
    public init(
        _ title: LocalizedStringKey,
        detail: String? = nil,
        tone: Tone = .normal,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        showsProgress: Bool = false,
        isEnabled: Bool = true,
        action: @escaping () -> Void,
    ) {
        self.title = title
        self.detail = detail
        self.tone = tone
        self.isSelected = isSelected
        self.showsChevron = showsChevron
        self.showsProgress = showsProgress
        self.isEnabled = isEnabled
        self.action = action
    }

    /// For a name that isn't a localization key: a product, a license.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - detail: The row's current state, trailing.
    ///   - tone: How the title reads.
    ///   - isSelected: The current pick, with a checkmark trailing.
    ///   - showsChevron: Whether the row opens something.
    ///   - showsProgress: A spinner in place of the detail.
    ///   - isEnabled: Whether the row runs its action.
    ///   - action: What the row runs when tapped.
    public init(
        verbatim title: String,
        detail: String? = nil,
        tone: Tone = .normal,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        showsProgress: Bool = false,
        isEnabled: Bool = true,
        action: @escaping () -> Void,
    ) {
        self.init(
            LocalizedStringKey(title),
            detail: detail,
            tone: tone,
            isSelected: isSelected,
            showsChevron: showsChevron,
            showsProgress: showsProgress,
            isEnabled: isEnabled,
            action: action,
        )
    }

    // MARK: - Body

    public var body: some View {
        SettingsAction(
            title,
            detail: detail,
            tone: tone == .destructive ? .destructive : tone == .prominent ? .prominent : .normal,
            isSelected: isSelected,
            showsChevron: showsChevron,
            showsProgress: showsProgress,
            isEnabled: isEnabled,
            action: action,
        )
        .environment(\.settingsRowFamily, .list)
    }
}
