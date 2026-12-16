//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// A settings row that opens another page.
@available(*, deprecated, message: "Use SettingsLink instead.")
public struct SettingsLinkRow<Value: Hashable>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let value: Value
    private let detail: String?
    private let symbol: SFSymbol?
    private let density: SettingsRowButton.Density
    private let action: (Value) -> Void

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - value: Where the row goes. iOS uses it for the navigation link.
    ///   - detail: The row's current state, trailing ("Not connected").
    ///   - symbol: An icon before the title when the row has one.
    ///   - density: How much room the row takes. A card uses `.compact`.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        _ title: LocalizedStringKey,
        value: Value,
        detail: String? = nil,
        symbol: SFSymbol? = nil,
        density: SettingsRowButton.Density = .regular,
        action: @escaping (Value) -> Void,
    ) {
        self.title = title
        self.value = value
        self.detail = detail
        self.symbol = symbol
        self.density = density
        self.action = action
    }

    /// For a name that isn't a localization key: a server, a person.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - value: Where the row goes.
    ///   - detail: The row's current state, trailing.
    ///   - symbol: An icon before the title.
    ///   - density: How much room the row takes.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        verbatim title: String,
        value: Value,
        detail: String? = nil,
        symbol: SFSymbol? = nil,
        density: SettingsRowButton.Density = .regular,
        action: @escaping (Value) -> Void,
    ) {
        self.init(
            LocalizedStringKey(title),
            value: value,
            detail: detail,
            symbol: symbol,
            density: density,
            action: action,
        )
    }

    // MARK: - Body

    public var body: some View {
        SettingsLink(
            title,
            value: value,
            detail: detail,
            symbol: symbol,
            density: density,
            action: action,
        )
        .environment(\.settingsRowFamily, .page)
    }
}
