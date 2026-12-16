//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// A settings row that opens another page.
///
/// On iOS the row is a `NavigationLink`, so the host registers its destination.
/// On tvOS and macOS the row calls `action`: a split-view detail column has to
/// push through the app's path, because a `NavigationLink` there resolves
/// against the column's shared stack.
///
/// ```swift
/// SettingsLink("Servers", value: .servers, detail: serverSummary) { value in
///     path.append(value)
/// }
/// ```
public struct SettingsLink<Value: Hashable>: View {

    // MARK: - Fields

    @Environment(\.settingsRowFamily) private var rowFamily

    private let title: LocalizedStringKey
    private let value: Value
    private let detail: String?
    private let symbol: SFSymbol?
    private let density: SettingsRowButton.Density
    private let isEnabled: Bool
    private let action: ((Value) -> Void)?

    // MARK: - Initializers

    /// - Parameters:
    ///   - title: The row's title.
    ///   - value: Where the row goes. iOS uses it for the navigation link.
    ///   - detail: The row's current state, trailing ("Not connected").
    ///   - symbol: An icon before the title when the row has one.
    ///   - density: How much room the row takes. A card uses `.compact`.
    ///   - isEnabled: Whether the row opens its page.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        _ title: LocalizedStringKey,
        value: Value,
        detail: String? = nil,
        symbol: SFSymbol? = nil,
        density: SettingsRowButton.Density = .regular,
        isEnabled: Bool = true,
        action: ((Value) -> Void)? = nil,
    ) {
        self.title = title
        self.value = value
        self.detail = detail
        self.symbol = symbol
        self.density = density
        self.isEnabled = isEnabled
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
    ///   - isEnabled: Whether the row opens its page.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        verbatim title: String,
        value: Value,
        detail: String? = nil,
        symbol: SFSymbol? = nil,
        density: SettingsRowButton.Density = .regular,
        isEnabled: Bool = true,
        action: ((Value) -> Void)? = nil,
    ) {
        self.init(
            LocalizedStringKey(title),
            value: value,
            detail: detail,
            symbol: symbol,
            density: density,
            isEnabled: isEnabled,
            action: action,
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

    @ViewBuilder
    private var listRow: some View {
        #if os(iOS)
            NavigationLink(value: value) {
                SettingsListRowContent(title: Text(title), detail: detail)
            }
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            .disabled(!isEnabled)
        #elseif os(tvOS)
            Button {
                guard isEnabled else { return }
                action?(value)
            } label: {
                HStack(spacing: Platform.spacing(.small)) {
                    LabeledContent(title) {
                        if let detail {
                            Text(detail)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    Chevron()
                }
                .frame(maxWidth: .infinity)
                .foregroundStyle(isEnabled ? .primary : .secondary)
            }
        #else
            Button {
                action?(value)
            } label: {
                HStack(spacing: Platform.spacing(.small)) {
                    Text(title)
                    Spacer(minLength: 12)
                    if let detail {
                        Text(detail)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Chevron()
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            .disabled(!isEnabled)
        #endif
    }

    // MARK: - Page row

    @ViewBuilder
    private var pageRow: some View {
        #if os(iOS)
            if density == .compact {
                Button {
                    action?(value)
                } label: {
                    pageLabel
                }
                .buttonStyle(.plain)
                .disabled(!isEnabled)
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
                .disabled(!isEnabled)
            }
        #elseif os(macOS)
            Button {
                action?(value)
            } label: {
                pageLabel
            }
            .buttonStyle(.plain)
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            .disabled(!isEnabled)
        #else
            SettingsRowButton(
                title,
                symbol: symbol,
                value: .fixed(detail),
                density: density == .compact ? .compact : .regular,
            ) {
                action?(value)
            }
            .disabled(!isEnabled)
        #endif
    }

    #if !os(tvOS)
        private var pageLabel: some View {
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
            .modifier(SettingsLinkPadding(density: density))
            .contentShape(.rect)
        }
    #endif
}

#if !os(tvOS)
    private struct SettingsLinkPadding: ViewModifier {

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
                    SettingsLink("Connection", value: 1, detail: "Connected") { _ in }
                }
            }
        #else
            SettingsPage {
                SettingsSection("Server") {
                    SettingsLink("Connection", value: 1, detail: "Connected") { _ in }
                }
            }
        #endif
    }
#endif
