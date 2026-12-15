//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A setting with a handful of choices, as one list row.
///
/// iOS shows the choices on a segmented control under the title. tvOS and
/// macOS keep the row to one line: tvOS flips two choices in place, and macOS
/// uses a menu picker. When the list is longer than `pageThreshold`, the row
/// calls `onPage` and the app shows a ``SettingsChoicePage``.
public struct SettingsListChoiceRow<Value: Hashable>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let options: [Value]
    private let label: (Value) -> String
    private let reason: String?
    private let isEnabled: Bool
    private let pageThreshold: Int?
    private let onPage: (() -> Void)?
    @Binding private var selection: Value

    // MARK: - Initializers

    /// - Parameters:
    ///   - title: The row's title.
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice on its segment ("Off", "Once",
    ///     "Loop").
    ///   - reason: Why the row can't be changed, trailing on the title line
    ///     ("Offline").
    ///   - isEnabled: Whether the row takes a click.
    ///   - pageThreshold: How many choices the row shows inline. Pass
    ///     `onPage` to use a page beyond that.
    ///   - onPage: The app's push for a list longer than `pageThreshold`.
    public init(
        _ title: LocalizedStringKey,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
        pageThreshold: Int? = nil,
        onPage: (() -> Void)? = nil,
    ) {
        self.title = title
        self.options = options
        self._selection = selection
        self.label = label
        self.reason = reason
        self.isEnabled = isEnabled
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
    ///   - pageThreshold: How many choices the row shows inline.
    ///   - onPage: The app's push for a list longer than `pageThreshold`.
    public init(
        verbatim title: String,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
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
            pageThreshold: pageThreshold,
            onPage: onPage,
        )
    }

    // MARK: - Body

    public var body: some View {
        if showsPage {
            pageLink
        } else {
            #if os(iOS)
                segmentedRow
            #elseif os(tvOS)
                inlineRow
            #else
                menuRow
            #endif
        }
    }

    // MARK: - Subviews

    #if os(iOS)
        private var segmentedRow: some View {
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
        private var inlineRow: some View {
            Button {
                guard isEnabled else { return }
                choose()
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
        private var menuRow: some View {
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
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            .disabled(!isEnabled)
        }
    #endif

    private var pageLink: some View {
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
        private func choose() {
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

#if DEBUG
    #Preview {
        SettingsList {
            SettingsListSection("Playback") {
                SettingsListChoiceRow(
                    "Quality",
                    options: [0, 1, 2],
                    selection: .constant(0),
                    label: { ["Automatic", "Original", "Compact"][$0] },
                )
            }
        }
    }
#endif
