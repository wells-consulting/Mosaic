//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// One option on a page that picks one of a list, with a checkmark on the
/// current pick.
///
/// Every option is a plain row on every platform. As a `SettingsAction`, the
/// Mac drew the picked option as a row and the others as push buttons.
///
///     ForEach(limits, id: \.self) { limit in
///         SettingsOption(verbatim: limit.label, isSelected: limit == current) {
///             current = limit
///         }
///     }
public struct SettingsOption: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let detail: String?
    private let isSelected: Bool
    private let isEnabled: Bool
    private let action: () -> Void

    // MARK: - Initializers

    /// - Parameters:
    ///   - title: The option's name.
    ///   - detail: More about the option, trailing ("Not connected").
    ///   - isSelected: Whether it's the current pick.
    ///   - isEnabled: Whether it can be picked.
    ///   - action: What picking it does.
    public init(
        _ title: LocalizedStringKey,
        detail: String? = nil,
        isSelected: Bool,
        isEnabled: Bool = true,
        action: @escaping () -> Void,
    ) {
        self.title = title
        self.detail = detail
        self.isSelected = isSelected
        self.isEnabled = isEnabled
        self.action = action
    }

    /// For a name that isn't a localization key: a server, a size.
    ///
    /// - Parameters:
    ///   - title: The option's name, as written.
    ///   - detail: More about the option, trailing.
    ///   - isSelected: Whether it's the current pick.
    ///   - isEnabled: Whether it can be picked.
    ///   - action: What picking it does.
    public init(
        verbatim title: String,
        detail: String? = nil,
        isSelected: Bool,
        isEnabled: Bool = true,
        action: @escaping () -> Void,
    ) {
        self.init(
            LocalizedStringKey(title),
            detail: detail,
            isSelected: isSelected,
            isEnabled: isEnabled,
            action: action,
        )
    }

    // MARK: - Body

    public var body: some View {
        var row = SettingsAction(
            title,
            detail: detail,
            isSelected: isSelected,
            isEnabled: isEnabled,
            action: action,
        )
        row.isOption = true
        return row
    }
}
