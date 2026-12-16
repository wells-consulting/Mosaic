//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A setting with a few fixed choices, as one row.
@available(*, deprecated, message: "Use SettingsChoice instead.")
public struct SettingsChoiceRow<Value: Hashable>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let options: [Value]
    private let label: (Value) -> String
    private let reason: String?
    private let isEnabled: Bool
    private let density: SettingsRowButton.Density
    private let pageThreshold: Int?
    private let onPage: (() -> Void)?
    @Binding private var selection: Value

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice ("Automatic", "Original").
    ///   - reason: Why the row can't be changed, trailing on the title line
    ///     ("Offline").
    ///   - isEnabled: Whether the row takes a click.
    ///   - density: How much room the row takes. A card uses `.compact`.
    ///   - pageThreshold: How many choices the row shows inline. Pass `onPage`
    ///     to use a page beyond that.
    ///   - onPage: The app's push for a list longer than `pageThreshold`.
    public init(
        _ title: LocalizedStringKey,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
        density: SettingsRowButton.Density = .regular,
        pageThreshold: Int? = nil,
        onPage: (() -> Void)? = nil,
    ) {
        self.title = title
        self.options = options
        self._selection = selection
        self.label = label
        self.reason = reason
        self.isEnabled = isEnabled
        self.density = density
        self.pageThreshold = pageThreshold
        self.onPage = onPage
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
            density: density,
            pageThreshold: pageThreshold,
            onPage: onPage,
        )
        .environment(\.settingsRowFamily, .page)
    }
}
