//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

public extension View {

    /// A text field after its title in a settings row. iOS and tvOS keep the
    /// field borderless with the text trailing, as Settings does. On the Mac
    /// a borderless field in a filled row didn't look like a field at all, so
    /// it gets a bezel, with the text leading as in any Mac text box.
    func mosaicSettingsFieldStyle() -> some View {
        #if os(macOS)
            // A Mac form draws the field's label too, beside the row's title
            textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.leading)
                .labelsHidden()
        #else
            multilineTextAlignment(.trailing)
        #endif
    }

    /// Applies a pill-shaped filled text field style on iOS matching the filled-row aesthetic.
    /// No-op on tvOS where the default style is already appropriate.
    func mosaicRoundedTextFieldStyle(_ backgroundTint: Color? = nil) -> some View {
        #if os(iOS)
            textFieldStyle(MosaicRoundedTextFieldStyle(backgroundTint: backgroundTint))
        #elseif os(macOS)
            textFieldStyle(.roundedBorder)
        #else
            self
        #endif
    }
}

/// The pill-shaped filled text field behind `.mosaicRoundedTextFieldStyle()`.
@MainActor
public struct MosaicRoundedTextFieldStyle: TextFieldStyle {

    @Environment(\.layout) private var layout

    let backgroundTint: Color?

    // swiftlint:disable:next identifier_name
    public func _body(configuration: TextField<_Label>) -> some View {
        configuration
            .padding(.horizontal, layout.widthConstrained ? 16 : 24)
            .frame(minHeight: 44)
            .background(
                Capsule()
                    .fill(backgroundTint ?? .clear),
            )
    }
}
