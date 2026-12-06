//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A setting with a few fixed choices, as one row.
///
/// iOS and macOS show a menu picker trailing, so the row stays one line and
/// the system draws the control. tvOS advances a `SettingsRowButton` through
/// the choices, one click per choice. A list with more than a handful belongs
/// on its own page, with the app's push.
public struct SettingsChoiceRow<Value: Hashable>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let options: [Value]
    private let label: (Value) -> String
    private let reason: String?
    private let isEnabled: Bool
    private let density: SettingsRowButton.Density
    @Binding private var selection: Value

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice ("Automatic", "Original").
    ///   - reason: Why the row can't be changed, trailing on the title line
    ///     ("Offline").
    ///   - isEnabled: Whether the row takes a click.
    ///   - density: How much room the row takes. A card uses `.compact`.
    public init(
        _ title: LocalizedStringKey,
        options: [Value],
        selection: Binding<Value>,
        label: @escaping (Value) -> String,
        reason: String? = nil,
        isEnabled: Bool = true,
        density: SettingsRowButton.Density = .regular,
    ) {
        self.title = title
        self.options = options
        self._selection = selection
        self.label = label
        self.reason = reason
        self.isEnabled = isEnabled
        self.density = density
    }

    // MARK: - Body

    public var body: some View {
        #if os(tvOS)
            SettingsRowButton(
                title,
                value: .fixed(label(selection)),
                chevron: false,
                density: density == .compact ? .compact : .regular,
            ) {
                advance()
            }
            .disabled(!isEnabled)
        #else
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
            .modifier(SettingsChoiceRowModifier(density: density))
            .disabled(!isEnabled)
        #endif
    }

    // MARK: - Helpers

    private func advance() {
        guard let index = options.firstIndex(of: selection) else { return }
        let next = options.index(after: index)
        selection = options[next == options.endIndex ? options.startIndex : next]
    }
}

// MARK: - Row chrome

private struct SettingsChoiceRowModifier: ViewModifier {

    let density: SettingsRowButton.Density

    @ViewBuilder
    func body(content: Content) -> some View {
        #if os(macOS)
            switch density {
            case .regular:
                content
            case .compact:
                content.padding(8)
            }
        #elseif os(iOS)
            switch density {
            case .regular:
                content
                    .listRowBackground(PaletteStore.shared.current.cardFill)
                    .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            case .compact:
                content.padding(8)
            }
        #else
            content
        #endif
    }
}

#if DEBUG
    #Preview {
        #if os(iOS)
            SettingsList {
                Section("Playback") {
                    SettingsChoiceRow(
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
                    SettingsChoiceRow(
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
