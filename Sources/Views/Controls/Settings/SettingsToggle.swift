//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// An on/off setting as a row.
///
/// Inside a `SettingsList` this is the platform's list toggle. Inside a
/// `SettingsPage` on tvOS it flips a `SettingsRowButton`, because the focus
/// engine owns the row there and a switch would be a second target.
public struct SettingsToggle: View {

    // MARK: - Fields

    @Environment(\.settingsRowFamily) private var rowFamily

    private let title: LocalizedStringKey
    private let symbol: SFSymbol?
    private let note: String?
    private let onLabel: String
    private let offLabel: String
    private let valueOverride: String?
    private let density: SettingsRowButton.Density
    private let isEnabled: Bool
    @Binding private var isOn: Bool

    // MARK: - Initializers

    /// - Parameters:
    ///   - title: The row's title.
    ///   - isOn: Whether the switch is on.
    ///   - symbol: An icon before the title on tvOS, where the row is a button.
    ///   - note: A second line under the title, for the reason the switch
    ///     can't move ("Turn off App Lock to change this.").
    ///   - onLabel: What tvOS says when on.
    ///   - offLabel: What tvOS says when off.
    ///   - valueOverride: Shown on tvOS instead of the on/off label.
    ///   - density: How much room the row takes. A card uses `.compact`.
    ///   - isEnabled: Whether the switch can move.
    public init(
        _ title: LocalizedStringKey,
        isOn: Binding<Bool>,
        symbol: SFSymbol? = nil,
        note: String? = nil,
        onLabel: String = "On",
        offLabel: String = "Off",
        valueOverride: String? = nil,
        density: SettingsRowButton.Density = .regular,
        isEnabled: Bool = true,
    ) {
        self.title = title
        self.symbol = symbol
        self.note = note
        self.onLabel = onLabel
        self.offLabel = offLabel
        self.valueOverride = valueOverride
        self.density = density
        self.isEnabled = isEnabled
        self._isOn = isOn
    }

    /// For a title that isn't a localization key: a scan option.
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
    ///   - isEnabled: Whether the switch can move.
    public init(
        verbatim title: String,
        isOn: Binding<Bool>,
        symbol: SFSymbol? = nil,
        note: String? = nil,
        onLabel: String = "On",
        offLabel: String = "Off",
        valueOverride: String? = nil,
        density: SettingsRowButton.Density = .regular,
        isEnabled: Bool = true,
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
            isEnabled: isEnabled,
        )
    }

    // MARK: - Body

    @ViewBuilder
    public var body: some View {
        switch rowFamily {
        case .list:
            listRow
        case .page:
            pageRow
        }
    }

    // MARK: - List row

    private var listRow: some View {
        Toggle(isOn: $isOn) {
            listLabel
        }
        #if os(macOS)
            .toggleStyle(.switch)
        #endif
        #if os(iOS) || os(macOS)
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #endif
        .disabled(!isEnabled)
    }

    private var listLabel: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            if let note {
                Text(note)
                    .mosaicFont(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Page row

    @ViewBuilder
    private var pageRow: some View {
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
            .disabled(!isEnabled)
        #else
            Toggle(isOn: $isOn) {
                pageLabel
            }
            #if os(macOS)
                .toggleStyle(.switch)
            #endif
            .modifier(SettingsToggleChrome(density: density))
            .disabled(!isEnabled)
        #endif
    }

    private var pageLabel: some View {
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

#if !os(tvOS)
    private struct SettingsToggleChrome: ViewModifier {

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
        SettingsList {
            SettingsListSection("Playback") {
                SettingsToggle("Include Previews", isOn: .constant(true))
            }
        }
    }
#endif
