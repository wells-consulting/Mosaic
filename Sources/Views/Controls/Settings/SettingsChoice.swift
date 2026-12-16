//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A setting with a handful of choices, as one row.
///
/// In a list on iOS the choices sit on a segmented control under the title.
/// In a page, and on macOS, the row stays one line: tvOS advances the choices
/// in place, and macOS uses a menu picker. When the list is longer than
/// `pageThreshold`, the row calls `onPage` and the app shows a
/// ``SettingsChoicePage``.
public struct SettingsChoice<Value: Hashable>: View {

    // MARK: - Fields

    @Environment(\.settingsRowFamily) private var rowFamily

    private let title: LocalizedStringKey
    private let options: [Value]
    private let label: (Value) -> String
    private let reason: String?
    private let isEnabled: Bool
    private let density: SettingsRowButton.Density
    private let pageThreshold: Int?
    private let onPage: (() -> Void)?
    @Binding private var selection: Value

    // MARK: - Initializers

    /// - Parameters:
    ///   - title: The row's title.
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice ("Automatic", "Original").
    ///   - reason: Why the row can't be changed, trailing on the title line
    ///     ("Offline").
    ///   - isEnabled: Whether the row takes a click.
    ///   - density: How much room the row takes. A card uses `.compact`.
    ///   - pageThreshold: How many choices the row shows inline. Pass `onPage`
    ///     to use a page beyond that.
    ///   - onPage: The app's push for a list longer than `pageThreshold`.
    public init(
        _ title: LocalizedStringKey,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
        density: SettingsRowButton.Density = .regular,
        pageThreshold: Int? = nil,
        onPage: (() -> Void)? = nil,
    ) {
        self.title = title
        self.options = options
        self._selection = selection
        self.label = label
        self.reason = reason
        self.isEnabled = isEnabled
        self.density = density
        self.pageThreshold = pageThreshold
        self.onPage = onPage
    }

    /// For a title that isn't a localization key: a server, a product.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice.
    ///   - reason: Why the row can't be changed.
    ///   - isEnabled: Whether the row takes a click.
    ///   - density: How much room the row takes.
    ///   - pageThreshold: How many choices the row shows inline.
    ///   - onPage: The app's push for a list longer than `pageThreshold`.
    public init(
        verbatim title: String,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
        density: SettingsRowButton.Density = .regular,
        pageThreshold: Int? = nil,
        onPage: (() -> Void)? = nil,
    ) {
        self.init(
            LocalizedStringKey(title),
            options: options,
            selection: selection,
            label: label,
            reason: reason,
            isEnabled: isEnabled,
            density: density,
            pageThreshold: pageThreshold,
            onPage: onPage,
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
        if showsPage {
            listPageLink
        } else {
            #if os(iOS)
                listSegmentedRow
            #elseif os(tvOS)
                listInlineRow
            #else
                listMenuRow
            #endif
        }
    }

    #if os(iOS)
        private var listSegmentedRow: some View {
            VStack(alignment: .leading, spacing: Platform.spacing(.small)) {
                titleLine
                Picker(title, selection: $selection) {
                    ForEach(options, id: \.self) { option in
                        Text(label(option)).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            .disabled(!isEnabled)
        }
    #endif

    #if os(tvOS)
        private var listInlineRow: some View {
            Button {
                guard isEnabled else { return }
                listChoose()
            } label: {
                HStack(spacing: Platform.spacing(.small)) {
                    Text(title)
                    Spacer(minLength: 12)
                    Text(reason ?? label(selection))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                .foregroundStyle(isEnabled ? .primary : .secondary)
            }
        }
    #endif

    #if os(macOS)
        private var listMenuRow: some View {
            HStack(spacing: Platform.spacing(.small)) {
                Text(title)
                Spacer(minLength: 12)
                if let reason {
                    Text(reason)
                        .foregroundStyle(.secondary)
                }
                Picker(title, selection: $selection) {
                    ForEach(options, id: \.self) { option in
                        Text(label(option)).tag(option)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                // The list tints its controls with the accent, which a menu
                // picker paints on its value. A Mac pop-up's value is the
                // label color.
                .tint(.primary)
            }
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            .disabled(!isEnabled)
        }
    #endif

    private var listPageLink: some View {
        Button {
            guard isEnabled else { return }
            onPage?()
        } label: {
            HStack(spacing: Platform.spacing(.small)) {
                Text(title)
                Spacer(minLength: 12)
                Text(reason ?? label(selection))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Chevron()
            }
            .contentShape(.rect)
        }
        #if os(tvOS)
            .foregroundStyle(isEnabled ? .primary : .secondary)
        #else
            .buttonStyle(.plain)
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #endif
        .disabled(!isEnabled)
    }

    // MARK: - Page row

    @ViewBuilder
    private var pageRow: some View {
        if showsPage {
            pageLink
        } else {
            #if os(tvOS)
                pageInlineRow
            #else
                pageInlinePicker
            #endif
        }
    }

    private var pageInlineRow: some View {
        SettingsRowButton(
            title,
            value: .fixed(label(selection)),
            chevron: false,
            density: density == .compact ? .compact : .regular,
        ) {
            advance()
        }
        .disabled(!isEnabled)
    }

    private var pageInlinePicker: some View {
        HStack(spacing: Platform.spacing(.small)) {
            Text(title)
            Spacer(minLength: 12)
            if let reason {
                Text(reason)
                    .foregroundStyle(.secondary)
            }
            Picker(title, selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Text(label(option)).tag(option)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
        }
        .modifier(SettingsChoicePageChrome(density: density))
        .disabled(!isEnabled)
    }

    @ViewBuilder
    private var pageLink: some View {
        #if os(tvOS)
            SettingsRowButton(
                title,
                value: .fixed(reason ?? label(selection)),
                chevron: true,
                density: density == .compact ? .compact : .regular,
            ) {
                onPage?()
            }
            .disabled(!isEnabled)
        #else
            Button {
                onPage?()
            } label: {
                HStack(spacing: Platform.spacing(.small)) {
                    Text(title)
                    Spacer(minLength: 12)
                    Text(reason ?? label(selection))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Chevron()
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .modifier(SettingsChoicePageChrome(density: density))
            .disabled(!isEnabled)
        #endif
    }

    private var titleLine: some View {
        HStack(spacing: Platform.spacing(.small)) {
            Text(title)
            Spacer(minLength: 12)
            if let reason {
                Text(reason)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Helpers

    private var showsPage: Bool {
        onPage != nil && options.count > (pageThreshold ?? Int.max)
    }

    #if os(tvOS)
        private func listChoose() {
            if options.count == 2 {
                advance()
            } else if showsPage {
                onPage?()
            } else {
                advance()
            }
        }
    #endif

    private func advance() {
        guard let index = options.firstIndex(of: selection) else { return }
        let next = options.index(after: index)
        selection = options[next == options.endIndex ? options.startIndex : next]
    }
}

private struct SettingsChoicePageChrome: ViewModifier {

    let density: SettingsRowButton.Density

    @ViewBuilder
    func body(content: Content) -> some View {
        #if os(tvOS)
            content
        #else
            switch density {
            case .regular:
                content
                    .listRowBackground(PaletteStore.shared.current.cardFill)
                    .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            case .compact:
                content.padding(8)
            }
        #endif
    }
}

#if DEBUG
    #Preview {
        #if os(iOS)
            SettingsList {
                Section("Playback") {
                    SettingsChoice(
                        "Quality",
                        options: [0, 1, 2],
                        selection: .constant(0),
                        label: { ["Automatic", "Original", "Compact"][$0] },
                    )
                }
            }
        #else
            SettingsPage {
                SettingsSection("Playback") {
                    SettingsChoice(
                        "Quality",
                        options: [0, 1, 2],
                        selection: .constant(0),
                        label: { ["Automatic", "Original", "Compact"][$0] },
                    )
                }
            }
        #endif
    }
#endif
