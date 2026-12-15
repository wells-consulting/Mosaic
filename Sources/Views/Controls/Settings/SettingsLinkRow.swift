//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// A settings row that opens another page.
///
/// On iOS the row is a `NavigationLink`, so the host registers its
/// destination. Everywhere else the row calls `action`: a Mac settings page
/// inside a split view has to push onto its own path, because a
/// `NavigationLink` in the detail column resolves against the column's stack.
///
/// ```swift
/// SettingsLinkRow("Servers", value: .servers, detail: serverSummary) { value in
///     path.append(value)
/// }
/// ```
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
        #if os(iOS)
            if density == .compact {
                Button {
                    action(value)
                } label: {
                    label
                }
                .buttonStyle(.plain)
            } else {
                NavigationLink(value: value) {
                    HStack(spacing: Platform.spacing(.small)) {
                        if let symbol {
                            Image(symbol)
                                .foregroundStyle(.secondary)
                        }
                        SettingsListRowContent(title: Text(title), detail: detail)
                    }
                }
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            }
        #elseif os(macOS)
            Button {
                action(value)
            } label: {
                label
            }
            .buttonStyle(.plain)
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #else
            SettingsRowButton(
                title,
                symbol: symbol,
                value: .fixed(detail),
                density: density == .compact ? .compact : .regular,
            ) {
                action(value)
            }
        #endif
    }

    // MARK: - Subviews

    #if !os(tvOS)
        private var label: some View {
            HStack(spacing: Platform.spacing(.small)) {
                if let symbol {
                    Image(symbol)
                        .foregroundStyle(.secondary)
                }
                Text(title)
                Spacer(minLength: 12)
                if let detail {
                    Text(detail)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Chevron()
            }
            .modifier(SettingsLinkRowPadding(density: density))
            .contentShape(.rect)
        }
    #endif
}

// MARK: - Padding

#if !os(tvOS)
    private struct SettingsLinkRowPadding: ViewModifier {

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

#if DEBUG
    #Preview {
        #if os(iOS)
            SettingsList {
                Section("Server") {
                    SettingsLinkRow("Connection", value: 1, detail: "Connected") { _ in }
                }
            }
        #else
            SettingsPage {
                SettingsSection("Server") {
                    SettingsLinkRow("Connection", value: 1, detail: "Connected") { _ in }
                }
            }
        #endif
    }
#endif
