//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A settings row that removes or erases something.
///
/// The title uses the system red. The confirmation that stops the action still
/// belongs to the app. On tvOS the row keeps the system focus effect.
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
        #if os(tvOS)
            button
        #elseif os(iOS)
            button
                .buttonStyle(.plain)
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #else
            button
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #endif
    }

    // MARK: - Subviews

    private var button: some View {
        Button(role: .destructive, action: action) {
            HStack(spacing: Platform.spacing(.small)) {
                Text(title)
                    .foregroundStyle(.red)
                Spacer(minLength: 12)
                if let detail {
                    Text(detail)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .contentShape(.rect)
        }
    }
}

#if DEBUG
    #Preview {
        #if os(iOS)
            SettingsList {
                Section("Storage") {
                    SettingsDestructiveRow("Delete Downloads", detail: "25 GB") {}
                }
            }
        #else
            SettingsPage {
                SettingsSection("Storage") {
                    SettingsDestructiveRow("Delete Downloads", detail: "25 GB") {}
                }
            }
        #endif
    }
#endif
