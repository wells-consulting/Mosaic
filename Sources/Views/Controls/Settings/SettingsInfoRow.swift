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

    // MARK: - Initializer

    /// - Parameter content: What the row shows.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    // MARK: - Body

    public var body: some View {
        #if os(tvOS)
            Button {
            } label: {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        #elseif os(iOS)
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #else
            content
                .frame(maxWidth: .infinity, alignment: .leading)
        #endif
    }
}

#if DEBUG
    #Preview {
        #if os(iOS)
            SettingsList {
                Section("Server") {
                    SettingsInfoRow {
                        LabeledContent("Version", value: "1.15.0")
                    }
                }
            }
        #else
            SettingsPage {
                SettingsSection("Server") {
                    SettingsInfoRow {
                        LabeledContent("Version", value: "1.15.0")
                    }
                }
            }
        #endif
    }
#endif
