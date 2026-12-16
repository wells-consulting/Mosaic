//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// An on/off setting as a list row with the system switch.
@available(*, deprecated, message: "Use SettingsToggle instead.")
public struct SettingsListToggleRow: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let note: String?
    private let isEnabled: Bool
    @Binding private var isOn: Bool

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - isOn: Whether the switch is on.
    ///   - note: A second line under the title, for the reason the switch
    ///     can't move ("Turn off App Lock to change this.").
    ///   - isEnabled: Whether the switch can move.
    public init(
        _ title: LocalizedStringKey,
        isOn: Binding<Bool>,
        note: String? = nil,
        isEnabled: Bool = true,
    ) {
        self.title = title
        self.note = note
        self.isEnabled = isEnabled
        self._isOn = isOn
    }

    /// For a title that isn't a localization key: a scan option.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - isOn: Whether the switch is on.
    ///   - note: A second line under the title.
    ///   - isEnabled: Whether the switch can move.
    public init(
        verbatim title: String,
        isOn: Binding<Bool>,
        note: String? = nil,
        isEnabled: Bool = true,
    ) {
        self.init(
            LocalizedStringKey(title),
            isOn: isOn,
            note: note,
            isEnabled: isEnabled,
        )
    }

    // MARK: - Body

    public var body: some View {
        SettingsToggle(
            title,
            isOn: $isOn,
            note: note,
            isEnabled: isEnabled,
        )
        .environment(\.settingsRowFamily, .list)
    }
}
