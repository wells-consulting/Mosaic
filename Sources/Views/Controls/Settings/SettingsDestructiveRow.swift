//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A settings row that removes or erases something.
@available(*, deprecated, message: "Use SettingsAction with .destructive tone instead.")
public struct SettingsDestructiveRow: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let detail: String?
    private let action: () -> Void

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - detail: What the action removes, when the title doesn't say it
    ///     ("25 GB", "None").
    ///   - action: What the row runs when tapped.
    public init(
        _ title: LocalizedStringKey,
        detail: String? = nil,
        action: @escaping () -> Void,
    ) {
        self.title = title
        self.detail = detail
        self.action = action
    }

    /// For a name that isn't a localization key: a product, a license.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - detail: What the action removes.
    ///   - action: What the row runs when tapped.
    public init(
        verbatim title: String,
        detail: String? = nil,
        action: @escaping () -> Void,
    ) {
        self.init(LocalizedStringKey(title), detail: detail, action: action)
    }

    // MARK: - Body

    public var body: some View {
        SettingsAction(
            title,
            detail: detail,
            tone: .destructive,
            action: action,
        )
        .environment(\.settingsRowFamily, .list)
    }
}
