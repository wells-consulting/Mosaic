//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A settings list row that opens another page.
///
/// On iOS the row is a `NavigationLink`, so the host registers the destination.
/// On tvOS and macOS the row calls `action`: a split-view detail column has to
/// push through the app's path, because a `NavigationLink` there resolves
/// against the column's shared stack.
public struct SettingsListLinkRow<Value: Hashable>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let value: Value
    private let detail: String?
    private let isEnabled: Bool
    private let action: (() -> Void)?

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - value: Where the row goes. iOS uses it for the navigation link.
    ///   - detail: The row's current state, trailing ("Not connected").
    ///   - isEnabled: Whether the row opens its page.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        _ title: LocalizedStringKey,
        value: Value,
        detail: String? = nil,
        isEnabled: Bool = true,
        action: (() -> Void)? = nil,
    ) {
        self.title = title
        self.value = value
        self.detail = detail
        self.isEnabled = isEnabled
        self.action = action
    }

    /// For a name that isn't a localization key: a server type, a person.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - value: Where the row goes.
    ///   - detail: The row's current state, trailing.
    ///   - isEnabled: Whether the row opens its page.
    ///   - action: The push for platforms that don't use a navigation link.
    public init(
        verbatim title: String,
        value: Value,
        detail: String? = nil,
        isEnabled: Bool = true,
        action: (() -> Void)? = nil,
    ) {
        self.init(
            LocalizedStringKey(title),
            value: value,
            detail: detail,
            isEnabled: isEnabled,
            action: action,
        )
    }

    // MARK: - Body

    public var body: some View {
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
                action?()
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
                action?()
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
}

#if DEBUG
    #Preview {
        SettingsList {
            SettingsListSection("Server") {
                SettingsListLinkRow("Connection", value: 1, detail: "Connected") {}
            }
        }
    }
#endif
