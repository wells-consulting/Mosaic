//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// The standard settings list: an inset-grouped list on iOS, the grouped list
/// on tvOS, and a grouped form or an inset list on macOS.
///
/// `SettingsPage` draws every row as a pill, which is right on a page where a
/// row is a focusable button. A list holds rows instead: a row is a row, and
/// the control lives inside it.
///
/// On the Mac, `.settingsStyle(.system)` gives the native grouped form and its
/// system spacing. `.settingsStyle(.themed)` paints the rows in the palette and
/// uses `.settingsMetrics(_:)` for the row heights and section gaps.
///
/// ```swift
/// SettingsList {
///     Section("Video") {
///         SettingsToggle("Include Previews", isOn: $includePreviews)
///         SettingsChoice("Quality", options: qualities, selection: $quality)
///     }
/// }
/// ```
public struct SettingsList<Content: View>: View {

    // MARK: - Fields

    @Environment(\.settingsStyle) private var style
    @Environment(\.settingsMetrics) private var metrics

    private let content: Content

    // MARK: - Initializer

    /// - Parameter content: The list's sections and rows.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    // MARK: - Body

    public var body: some View {
        #if os(iOS)
            List {
                content
            }
            .listStyle(.insetGrouped)
            // The page draws the background; a list background would cover it
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 44)
            // Hosts may have applied a custom button style to the page. Inside
            // a list the row is the button, so go back to the platform default.
            .buttonStyle(.automatic)
            .tint(PaletteStore.shared.current.accentControl)
            // Insetting the content, not framing the list, keeps the scroll
            // edge effect under the navigation bar full width
            .modifier(SettingsColumnModifier())
            .environment(\.settingsRowFamily, .list)
        #elseif os(tvOS)
            List {
                content
            }
            // The hosts give their pages Mosaic's pill buttons. Settings rows
            // are the system's.
            .buttonStyle(.automatic)
            .listStyle(.grouped)
            // A list draws button titles, and every focused row, in the tint.
            // Mirage's accent is white, which put white titles on the white
            // focused platter. Primary is white on the rows and black on the
            // focused platter, as in the Settings app.
            .tint(.primary)
            .environment(\.settingsRowFamily, .list)
        #else
            macList
                .environment(\.settingsRowFamily, .list)
        #endif
    }

    #if os(macOS)
        @ViewBuilder
        private var macList: some View {
            switch style {
            case .system:
                // A grouped form ignores listRowBackground, so it keeps the
                // system row fill. The system also sets its spacing.
                Form {
                    content
                }
                .formStyle(.grouped)
                .buttonStyle(.automatic)
                .tint(PaletteStore.shared.current.accentControl)
            case .themed:
                List {
                    content
                        .listRowInsets(
                            EdgeInsets(
                                top: metrics.rowVerticalInset,
                                leading: metrics.rowHorizontalInset,
                                bottom: metrics.rowVerticalInset,
                                trailing: metrics.rowHorizontalInset,
                            )
                        )
                }
                .listStyle(.inset)
                // The page draws the background; a list background would cover it
                .scrollContentBackground(.hidden)
                .environment(\.defaultMinListRowHeight, metrics.rowMinHeight)
                .environment(\.defaultMinListHeaderHeight, metrics.headingMinHeight)
                // Hosts may have applied a custom button style to the page. Inside
                // a list the row is the button, so go back to the platform default.
                .buttonStyle(.automatic)
                .tint(PaletteStore.shared.current.accentControl)
            }
        }
    #endif
}
