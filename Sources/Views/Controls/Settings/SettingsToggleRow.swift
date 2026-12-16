//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// An on/off setting as a row.
@available(*, deprecated, message: "Use SettingsToggle instead.")
public struct SettingsToggleRow: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let symbol: SFSymbol?
    private let note: String?
    private let onLabel: String
    private let offLabel: String
    private let valueOverride: String?
    private let density: SettingsRowButton.Density
    @Binding private var isOn: Bool

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - isOn: Whether the switch is on.
    ///   - symbol: An icon before the title on tvOS, where the row is a button.
    ///   - note: A second line under the title, for the reason the switch
    ///     can't move ("Turn off App Lock to change this.").
    ///   - onLabel: What tvOS says when on.
    ///   - offLabel: What tvOS says when off.
    ///   - valueOverride: Shown on tvOS instead of the on/off label
    ///     ("Hidden by App Lock").
    ///   - density: How much room the row takes. A card uses `.compact`.
    public init(
        _ title: LocalizedStringKey,
        isOn: Binding<Bool>,
        symbol: SFSymbol? = nil,
        note: String? = nil,
        onLabel: String = "On",
        offLabel: String = "Off",
        valueOverride: String? = nil,
        density: SettingsRowButton.Density = .regular,
    ) {
        self.title = title
        self.symbol = symbol
        self.note = note
        self.onLabel = onLabel
        self.offLabel = offLabel
        self.valueOverride = valueOverride
        self.density = density
        self._isOn = isOn
    }

    /// For a name that isn't a localization key: a card, a product.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - isOn: Whether the switch is on.
    ///   - symbol: An icon before the title on tvOS.
    ///   - note: A second line under the title.
    ///   - onLabel: What tvOS says when on.
    ///   - offLabel: What tvOS says when off.
    ///   - valueOverride: Shown on tvOS instead of the on/off label.
    ///   - density: How much room the row takes.
    public init(
        verbatim title: String,
        isOn: Binding<Bool>,
        symbol: SFSymbol? = nil,
        note: String? = nil,
        onLabel: String = "On",
        offLabel: String = "Off",
        valueOverride: String? = nil,
        density: SettingsRowButton.Density = .regular,
    ) {
        self.init(
            LocalizedStringKey(title),
            isOn: isOn,
            symbol: symbol,
            note: note,
            onLabel: onLabel,
            offLabel: offLabel,
            valueOverride: valueOverride,
            density: density,
        )
    }

    // MARK: - Body

    public var body: some View {
        SettingsToggle(
            title,
            isOn: $isOn,
            symbol: symbol,
            note: note,
            onLabel: onLabel,
            offLabel: offLabel,
            valueOverride: valueOverride,
            density: density,
        )
        .environment(\.settingsRowFamily, .page)
    }
}
