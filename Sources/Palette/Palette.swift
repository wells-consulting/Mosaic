//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// One named color scheme, mapping semantic roles to concrete `Color` values.
///
/// Roles that adapt to light/dark appearance should build their value with
/// `Color(light:dark:)`, mirroring asset-catalog adaptivity. Publish the active
/// palette through `PaletteStore` — SwiftUI tracks reads during `body`
/// evaluation, so swapping palettes invalidates every view that read a token.
///
///     struct Midnight: Palette {
///         let id = "mosaic.midnight"
///         let name = "Midnight"
///         var cardFill = Color(light: Color(red: 0.95, green: 0.95, blue: 0.95),
///                              dark: Color(red: 0.12, green: 0.12, blue: 0.14))
///         // ...
///     }
public protocol Palette: Sendable {

    /// Stable identifier used for persistence across launches.
    var id: String { get }

    /// Localized display name for the settings picker.
    var name: String { get }

    // MARK: - Surfaces

    /// Filled surface of cards and panels.
    var cardFill: Color { get }

    /// Hairline border around cards and panels.
    var cardBorder: Color { get }

    /// Background of rows in lists and forms.
    var rowBackground: Color { get }

    // MARK: - Neutral button surfaces

    /// Top gradient stop of regular neutral buttons.
    var neutralRegularTop: Color { get }

    /// Bottom gradient stop of regular neutral buttons.
    var neutralRegularBottom: Color { get }

    /// Top gradient stop of prominent neutral buttons.
    var neutralProminentTop: Color { get }

    /// Bottom gradient stop of prominent neutral buttons.
    var neutralProminentBottom: Color { get }

    /// Label text on neutral button surfaces.
    var neutralLabel: Color { get }

    // MARK: - Tints

    /// Accent fill for controls, indicators and selected rows.
    var accentTint: Color { get }

    /// Tint for system-drawn controls: switches, sliders, pickers and text
    /// field carets.
    ///
    /// This is a different job from `accentTint`, which fills a surface behind
    /// a light label, and from `accentLabel`, which is text on a surface. A
    /// control tint has to read against the app's cards and still carry a
    /// white thumb or indicator, so a scheme may need a value between those
    /// two. Defaults to `accentLabel`.
    var accentControl: Color { get }

    /// Tint for bar chrome that sits under system-drawn labels — the tab-bar
    /// selection fill. Defaults to `accentTint`; schemes may deepen it so the
    /// system's white-on-pill highlight stays legible where a bright accent
    /// would shout.
    var tabBarTint: Color { get }

    /// Fill for a destructive action or an error state.
    var errorTint: Color { get }

    /// Fill for a caution or a pending state.
    var warningTint: Color { get }

    /// Fill for a healthy or completed state.
    var successTint: Color { get }

    // MARK: - Labels

    /// Text and symbol color for accent content.
    var accentLabel: Color { get }

    /// Text and symbol color for an error.
    var errorLabel: Color { get }

    /// Text and symbol color for a warning.
    var warningLabel: Color { get }

    // MARK: - Gradients

    /// Center → edge radial vignette painted behind content.
    var vignette: [Color] { get }

    /// Start → end colors of linear progress bars.
    var progress: [Color] { get }

    // MARK: - App-defined colors

    /// Per-app color slots beyond the frozen base roles above. Apps declare
    /// their own `ColorToken`s and fill them per scheme; readers use
    /// `color(_:)` with a fallback so schemes predating a token keep
    /// rendering. Defaults to empty, so apps without app colors compile untouched.
    var app: [ColorToken: Color] { get }

    /// Resolves `token` against `app`, or nil when this scheme defines no
    /// value for it. Prefer a typed accessor per token family with a fallback
    /// over calling this directly.
    func color(_ token: ColorToken) -> Color?
}

public extension Palette {

    /// Defaults to `accentLabel`.
    var accentControl: Color { accentLabel }

    /// Defaults to `accentTint`.
    var tabBarTint: Color { accentTint }

    /// The tint for a regular glass surface.
    ///
    /// Untinted `.regular` glass all but disappears on a flat background, so the
    /// default carries a faint white lift. A light palette should override this.
    var glassRegularTint: Color { .white.opacity(0.08) }

    /// The tint for a prominent glass surface.
    var glassProminentTint: Color { neutralProminentBottom }
}

public extension Palette {

    /// No app colors by default.
    var app: [ColorToken: Color] { [:] }

    /// Looks the token up in `app`.
    func color(_ token: ColorToken) -> Color? {
        app[token]
    }
}
