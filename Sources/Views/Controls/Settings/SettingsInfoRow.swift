//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A read-only row in a settings list.
///
/// Use it for a value, a short table or a sentence with no action. On tvOS the
/// row still takes focus, so the page scrolls and the value is read out.
public struct SettingsInfoRow<Content: View>: View {

    // MARK: - Fields

    private let content: Content
    private let density: SettingsRowButton.Density

    // MARK: - Initializer

    /// - Parameters:
    ///   - content: What the row shows.
    ///   - density: How much room the row takes. A card uses `.compact`.
    public init(
        density: SettingsRowButton.Density = .regular,
        @ViewBuilder content: () -> Content,
    ) {
        self.content = content()
        self.density = density
    }

    // MARK: - Body

    public var body: some View {
        #if os(tvOS)
            Button {
            } label: {
                content
                    .modifier(SettingsInfoRowPadding(density: density))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        #elseif os(iOS)
            content
                .modifier(SettingsInfoRowPadding(density: density))
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #else
            content
                .modifier(SettingsInfoRowPadding(density: density))
                .frame(maxWidth: .infinity, alignment: .leading)
        #endif
    }
}

// MARK: - Padding

private struct SettingsInfoRowPadding: ViewModifier {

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

#if DEBUG
    #Preview {
        #if os(iOS)
            SettingsList {
                Section("Server") {
                    SettingsInfoRow {
                        LabeledContent("Version", value: "1.17.1")
                    }
                }
            }
        #else
            SettingsPage {
                SettingsSection("Server") {
                    SettingsInfoRow {
                        LabeledContent("Version", value: "1.17.1")
                    }
                }
            }
        #endif
    }
#endif
