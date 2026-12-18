//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// The page's own buttons, after a group: Export, Send, Run Again.
///
/// On the Mac they're push buttons in a line on the trailing side, under the
/// group, where System Settings puts its Advanced… and Restore Defaults…
/// buttons. A button alone in a filled row looked like an empty field with a
/// button stuck to its end. List them in the Mac's order, the default button
/// last. iOS and tvOS show them as action rows in a section of their own.
///
///     SettingsButtons {
///         SettingsAction("Cancel", action: cancel)
///         SettingsAction("Import", tone: .prominent, action: apply)
///     } footer: {
///         Text("Your servers are kept.")
///     }
///
/// Use it in a ``SettingsList``, with ``SettingsAction`` buttons.
public struct SettingsButtons<Content: View, Footer: View>: View {

    // MARK: - Fields

    private let content: Content
    private let footer: Footer

    // MARK: - Initializers

    /// - Parameter content: The buttons, as `SettingsAction`s.
    public init(@ViewBuilder content: () -> Content) where Footer == EmptyView {
        self.content = content()
        self.footer = EmptyView()
    }

    /// - Parameters:
    ///   - content: The buttons, as `SettingsAction`s.
    ///   - footer: Text under the buttons.
    public init(
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer,
    ) {
        self.content = content()
        self.footer = footer()
    }

    // MARK: - Body

    public var body: some View {
        #if os(macOS)
            // A section with no rows draws no group, only its footer
            Section {
            } footer: {
                VStack(alignment: .leading, spacing: Platform.spacing(.small)) {
                    HStack(spacing: Platform.spacing(.small)) {
                        Spacer(minLength: 0)
                        content
                    }
                    .environment(\.settingsInButtons, true)
                    footer
                }
            }
        #else
            Section {
                content
            } footer: {
                footer
            }
        #endif
    }
}

extension EnvironmentValues {

    /// True inside `SettingsButtons`, where a Mac `SettingsAction` is only its
    /// button.
    @Entry var settingsInButtons: Bool = false
}
