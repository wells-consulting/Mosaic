//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// The standard settings list: an inset-grouped list on iOS, the grouped list
/// on tvOS, and an inset list on macOS.
///
/// `SettingsPage` draws every row as a pill, which is right on a page where a
/// row is a focusable button. A list holds rows instead: a row is a row, and
/// the control lives inside it.
///
/// ```swift
/// SettingsList {
///     Section("Video") {
///         SettingsListToggleRow("Include Previews", isOn: $includePreviews)
///         SettingsListChoiceRow("Quality", options: qualities, selection: $quality)
///     }
/// }
/// ```
public struct SettingsList<Content: View>: View {

    // MARK: - Fields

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
        #else
            // A grouped Form on macOS ignores listRowBackground, so the rows
            // paint their palette fill in a List instead.
            List {
                content
                    // The inset list pads a row to 24 points; the grouped form
                    // gives it 36.
                    .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
            }
            .listStyle(.inset)
            // The page draws the background; a list background would cover it
            .scrollContentBackground(.hidden)
            // Restore the grouped form's section spacing. Its heading sits 30
            // points below the previous section and 10 above its first row;
            // a 36-point heading row gives the title the same room.
            .environment(\.defaultMinListRowHeight, 36)
            .environment(\.defaultMinListHeaderHeight, 36)
            // Hosts may have applied a custom button style to the page. Inside
            // a list the row is the button, so go back to the platform default.
            .buttonStyle(.automatic)
            .tint(PaletteStore.shared.current.accentControl)
        #endif
    }
}
