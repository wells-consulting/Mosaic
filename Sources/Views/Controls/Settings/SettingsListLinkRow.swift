//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A settings list row that opens another page.
@available(*, deprecated, message: "Use SettingsLink instead.")
public struct SettingsListLinkRow<Value: Hashable>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let value: Value
    private let detail: String?
    private let isEnabled: Bool
    private let action: (() -> Void)?

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - value: Where the row goes. iOS uses it for the navigation link.
    ///   - detail: The row's current state, trailing ("Not connected").
    ///   - isEnabled: Whether the row opens its page.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        _ title: LocalizedStringKey,
        value: Value,
        detail: String? = nil,
        isEnabled: Bool = true,
        action: (() -> Void)? = nil,
    ) {
        self.title = title
        self.value = value
        self.detail = detail
        self.isEnabled = isEnabled
        self.action = action
    }

    /// For a name that isn't a localization key: a server type, a person.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - value: Where the row goes.
    ///   - detail: The row's current state, trailing.
    ///   - isEnabled: Whether the row opens its page.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        verbatim title: String,
        value: Value,
        detail: String? = nil,
        isEnabled: Bool = true,
        action: (() -> Void)? = nil,
    ) {
        self.init(
            LocalizedStringKey(title),
            value: value,
            detail: detail,
            isEnabled: isEnabled,
            action: action,
        )
    }

    // MARK: - Body

    public var body: some View {
        SettingsLink(
            title,
            value: value,
            detail: detail,
            isEnabled: isEnabled,
            action: action.map { tap in { _ in tap() } },
        )
        .environment(\.settingsRowFamily, .list)
    }
}
