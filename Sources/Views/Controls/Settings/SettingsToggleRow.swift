//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// An on/off setting as a row.
///
/// iOS and macOS use the system switch, so the row stays a real `Toggle` in a
/// list or form. tvOS flips a `SettingsRowButton`, because the focus engine
/// owns a row there and a switch would be a second target.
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
        #if os(tvOS)
            SettingsRowButton(
                title,
                symbol: symbol,
                value: .fixed(valueOverride ?? (isOn ? onLabel : offLabel)),
                chevron: false,
                density: density == .compact ? .compact : .regular,
            ) {
                isOn.toggle()
            }
        #else
            Toggle(isOn: $isOn) {
                label
            }
            #if os(macOS)
                .toggleStyle(.switch)
                .modifier(SettingsToggleRowPadding(density: density))
            #else
                .modifier(SettingsToggleRowIOSModifier(density: density))
            #endif
        #endif
    }

    // MARK: - Subviews

    private var label: some View {
        VStack(alignment: .leading, spacing: Platform.spacing(.xsmall)) {
            Text(title)
            if let note {
                Text(note)
                    .mosaicFont(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Padding

#if os(macOS)
    private struct SettingsToggleRowPadding: ViewModifier {

        let density: SettingsRowButton.Density

        @ViewBuilder
        func body(content: Content) -> some View {
            switch density {
            case .regular:
                content
            case .compact:
                content.padding(8)
            }
        }
    }
#endif

#if os(iOS)
    private struct SettingsToggleRowIOSModifier: ViewModifier {

        let density: SettingsRowButton.Density

        @ViewBuilder
        func body(content: Content) -> some View {
            switch density {
            case .regular:
                content
                    .listRowBackground(PaletteStore.shared.current.cardFill)
                    .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            case .compact:
                content.padding(8)
            }
        }
    }
#endif

#if DEBUG
    #Preview {
        #if os(iOS)
            SettingsList {
                Section("Playback") {
                    SettingsToggleRow("Include Previews", isOn: .constant(true))
                }
            }
        #else
            SettingsPage {
                SettingsSection("Playback") {
                    SettingsToggleRow("Include Previews", isOn: .constant(true))
                }
            }
        #endif
    }
#endif
