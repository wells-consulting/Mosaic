//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A page of choices with the current one checked.
///
/// The page draws the rows and reports the pick. The app owns the navigation:
/// push it, present it or put it in a settings column, then dismiss it from
/// `onSelect`.
public struct SettingsChoicePage<Value: Hashable>: View {

    // MARK: - Fields

    private let options: [Value]
    private let selection: Value
    private let label: (Value) -> String
    private let onSelect: (Value) -> Void

    // MARK: - Initializer

    /// - Parameters:
    ///   - options: The choices.
    ///   - selection: The current choice.
    ///   - label: The text for a choice.
    ///   - onSelect: What to run when a choice is picked.
    public init(
        options: [Value],
        selection: Value,
        label: @escaping (Value) -> String,
        onSelect: @escaping (Value) -> Void,
    ) {
        self.options = options
        self.selection = selection
        self.label = label
        self.onSelect = onSelect
    }

    // MARK: - Body

    public var body: some View {
        #if os(iOS) || os(macOS)
            SettingsList {
                Section {
                    rows
                }
            }
        #elseif os(tvOS)
            List {
                Section {
                    rows
                }
            }
            .listStyle(.grouped)
            .buttonStyle(.automatic)
            .tint(.primary)
        #endif
    }

    // MARK: - Subviews

    private var rows: some View {
        ForEach(options, id: \.self) { option in
            #if os(tvOS)
                Button {
                    onSelect(option)
                } label: {
                    rowLabel(option)
                }
            #else
                Button {
                    onSelect(option)
                } label: {
                    rowLabel(option)
                }
                .buttonStyle(.plain)
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
                #if os(macOS)
                    // Keep the grouped form's row height on the Mac
                    .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                #endif
            #endif
        }
    }

    private func rowLabel(_ option: Value) -> some View {
        HStack(spacing: Platform.spacing(.small)) {
            Text(label(option))
            Spacer(minLength: 12)
            if option == selection {
                Image(.checkmark)
                    .foregroundStyle(PaletteStore.shared.current.accentLabel)
            }
        }
        .contentShape(.rect)
    }
}

#if DEBUG
    #Preview {
        SettingsChoicePage(
            options: ["Automatic", "Original", "Compact"],
            selection: "Automatic",
            label: { $0 },
            onSelect: { _ in },
        )
    }
#endif
