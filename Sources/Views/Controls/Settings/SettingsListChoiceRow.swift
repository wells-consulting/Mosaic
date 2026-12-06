//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

#if os(iOS)

    import SwiftUI

    /// A setting with a handful of choices, as one list row: the title, then
    /// the choices as a segmented control under it.
    ///
    /// This is the shape System Settings gives its Appearance row. When the
    /// list is longer than `pageThreshold`, the row calls `onPage` and the app
    /// shows a ``SettingsChoicePage``.
    ///
    /// Keep `label` to a word or two: a segment truncates faster than a row.
    public struct SettingsListChoiceRow<Value: Hashable>: View {

        // MARK: - Fields

        private let title: LocalizedStringKey
        private let options: [Value]
        private let label: (Value) -> String
        private let reason: String?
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
        ///   - pageThreshold: How many choices the row shows inline. Pass
        ///     `onPage` to use a page beyond that.
        ///   - onPage: The app's push for a list longer than `pageThreshold`.
        public init(
            _ title: LocalizedStringKey,
            options: [Value],
            selection: Binding<Value>,
            label: @escaping (Value) -> String,
            reason: String? = nil,
            pageThreshold: Int? = nil,
            onPage: (() -> Void)? = nil,
        ) {
            self.title = title
            self.options = options
            self._selection = selection
            self.label = label
            self.reason = reason
            self.pageThreshold = pageThreshold
            self.onPage = onPage
        }

        /// For a title that isn't a localization key: a server, a product.
        ///
        /// - Parameters:
        ///   - title: The row's title, as written.
        ///   - options: The choices.
        ///   - selection: The current choice.
        ///   - label: The text for a choice on its segment.
        ///   - reason: Why the row can't be changed.
        ///   - pageThreshold: How many choices the row shows inline.
        ///   - onPage: The app's push for a list longer than `pageThreshold`.
        public init(
            verbatim title: String,
            options: [Value],
            selection: Binding<Value>,
            label: @escaping (Value) -> String,
            reason: String? = nil,
            pageThreshold: Int? = nil,
            onPage: (() -> Void)? = nil,
        ) {
            self.init(
                LocalizedStringKey(title),
                options: options,
                selection: selection,
                label: label,
                reason: reason,
                pageThreshold: pageThreshold,
                onPage: onPage,
            )
        }

        // MARK: - Body

        public var body: some View {
            if showsPage {
                pageLink
            } else {
                segmentedRow
            }
        }

        // MARK: - Subviews

        private var segmentedRow: some View {
            VStack(alignment: .leading, spacing: Platform.spacing(.small)) {
                HStack(spacing: Platform.spacing(.small)) {
                    Text(title)
                    Spacer(minLength: 12)
                    if let reason {
                        Text(reason)
                            .foregroundStyle(.secondary)
                    }
                }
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
        }

        private var pageLink: some View {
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
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        }

        // MARK: - Helpers

        private var showsPage: Bool {
            onPage != nil && options.count > (pageThreshold ?? Int.max)
        }
    }

    #if DEBUG
        #Preview {
            SettingsList {
                Section("Playback") {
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

#endif
