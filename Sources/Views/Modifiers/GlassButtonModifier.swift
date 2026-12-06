//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

public extension View {

    /// Applies the shared glass pill on iOS where toolbar and inline buttons
    /// need an explicit bordered appearance. No-op on tvOS where the default
    /// styles are already appropriate.
    ///
    /// Uses `.large` control size (~50pt) on all iOS form factors so standalone
    /// button pills use the same internal padding as `mosaicGlassMenuContent()` menus.
    func mosaicGlassButtonStyle() -> some View {
        #if os(iOS)
            modifier(AdaptiveButtonStyleModifier())
        #else
            self
        #endif
    }
}

#if os(iOS)
    private struct AdaptiveButtonStyleModifier: ViewModifier {

        @Environment(\.insideButtonGroup) private var insideButtonGroup

        func body(content: Content) -> some View {
            if insideButtonGroup {
                // Parent `GlassButtonGroup` provides the shared pill — render the button
                // borderless so we don't get nested glass layers. `SymbolButton` gives
                // its label a 44pt frame in this mode, since the label is the hit
                // region and a bare glyph is below the minimum.
                content
                    .buttonStyle(.borderless)
            } else {
                // Standalone button: use explicit padding matching the menu path
                // so buttons and menus render at identical sizes. `.glass().controlSize(.large)`
                // adds more horizontal padding than the 16pt used by `mosaicGlassMenuContent()`,
                // so we apply the glass effect directly with the same insets as the menu path.
                content
                    .buttonStyle(.mosaicGlass)
            }
        }
    }

    public extension ButtonStyle where Self == StandaloneGlassButtonStyle {
        /// A standalone glass pill for a toolbar or inline button.
        static var mosaicGlass: StandaloneGlassButtonStyle {
            .init()
        }
    }

    /// The glass pill behind `mosaicGlassButtonStyle()`.
    public struct StandaloneGlassButtonStyle: ButtonStyle {

        /// Creates the glass button style.
        public init() {}
        public func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .padding(.vertical, 16)
                .padding(.horizontal)
                .frame(minHeight: 22)
                .mosaicGlassSurface(
                    .init(
                        tint: PaletteStore.shared.current.glassRegularTint,
                        isInteractive: true,
                    ),
                    in: Capsule(),
                )
                .mosaicGlassPressFeedback(configuration.isPressed)
        }
    }
#endif
