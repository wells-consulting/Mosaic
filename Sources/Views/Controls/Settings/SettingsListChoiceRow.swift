//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A setting with a handful of choices, as one list row.
@available(*, deprecated, message: "Use SettingsChoice instead.")
public struct SettingsListChoiceRow<Value: Hashable>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let options: [Value]
    private let label: (Value) -> String
    private let reason: String?
    private let isEnabled: Bool
    private let pageThreshold: Int?
    private let onPage: (() -> Void)?
    @Binding private var selection: Value

    // MARK: - Initializers

    /// - Parameters:
    ///   - title: The row's title.
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice on its segment ("Off", "Once",
    ///     "Loop").
    ///   - reason: Why the row can't be changed, trailing on the title line
    ///     ("Offline").
    ///   - isEnabled: Whether the row takes a click.
    ///   - pageThreshold: How many choices the row shows inline. Pass
    ///     `onPage` to use a page beyond that.
    ///   - onPage: The app's push for a list longer than `pageThreshold`.
    public init(
        _ title: LocalizedStringKey,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
        pageThreshold: Int? = nil,
        onPage: (() -> Void)? = nil,
    ) {
        self.title = title
        self.options = options
        self._selection = selection
        self.label = label
        self.reason = reason
        self.isEnabled = isEnabled
        self.pageThreshold = pageThreshold
        self.onPage = onPage
    }

    /// For a title that isn't a localization key: a server, a product.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice.
    ///   - reason: Why the row can't be changed.
    ///   - isEnabled: Whether the row takes a click.
    ///   - pageThreshold: How many choices the row shows inline.
    ///   - onPage: The app's push for a list longer than `pageThreshold`.
    public init(
        verbatim title: String,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
        pageThreshold: Int? = nil,
        onPage: (() -> Void)? = nil,
    ) {
        self.init(
            LocalizedStringKey(title),
            options: options,
            selection: selection,
            label: label,
            reason: reason,
            isEnabled: isEnabled,
            pageThreshold: pageThreshold,
            onPage: onPage,
        )
    }

    // MARK: - Body

    public var body: some View {
        SettingsChoice(
            title,
            options: options,
            selection: $selection,
            label: label,
            reason: reason,
            isEnabled: isEnabled,
            pageThreshold: pageThreshold,
            onPage: onPage,
        )
        .environment(\.settingsRowFamily, .list)
    }
}
