//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// A button whose label is a single SF symbol image.
///
/// Centralises icon-only button styling: `accessibilityLabel` is required here
/// so it cannot be accidentally omitted, and `tint` covers the common case of
/// a state-driven foreground color (e.g. a filled vs. outline heart icon).
/// Platform-level visual treatment (glass effect, control size) is applied by
/// the containing layout, inside a toolbar for example.
public struct SymbolButton: View {

    #if os(iOS)
        @Environment(\.insideButtonGroup) private var insideButtonGroup
    #endif

    let symbol: SFSymbol
    let role: ButtonRole?
    let accessibilityLabel: String
    let action: () -> Void

    /// - Parameters:
    ///   - symbol: The icon to draw.
    ///   - role: An optional button role, such as `.destructive`.
    ///   - accessibilityLabel: The text VoiceOver reads. Required.
    ///   - action: What the button runs when pressed.
    public init(
        _ symbol: SFSymbol,
        role: ButtonRole? = nil,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.symbol = symbol
        self.role = role
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(role: role) {
            action()
        } label: {
            Image(symbol)
                .symbolRenderingMode(.hierarchical)
                // Inside a shared pill the label is the hit region, and a bare
                // glyph is about 17 by 22 points. Standalone buttons get their
                // padding from the glass style instead.
                .frame(minWidth: hitTarget, minHeight: hitTarget)
                .contentShape(.rect)
        }
        .accessibilityLabel(accessibilityLabel)
        .mosaicGlassButtonStyle()
    }

    private var hitTarget: CGFloat? {
        #if os(iOS)
            insideButtonGroup ? 44 : nil
        #else
            nil
        #endif
    }
}
