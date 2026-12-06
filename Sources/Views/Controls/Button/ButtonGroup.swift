//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

// MARK: - ButtonGroup

/// A horizontal cluster of controls rendered inside a single shared pill,
/// matching the grouped-control treatment the system applies to `ToolbarItemGroup` on iOS 26.
///
/// On iOS 18 through 25 the pill is a tinted material. On tvOS and macOS the
/// controls are laid out without a shared surface.
///
/// Use this anywhere a small cluster of controls should read as one capsule:
/// - A header's actions, sort and status slots
/// - Image viewer / video player on-screen overlays where the system toolbar is hidden
/// - Any custom inline control row
///
/// Children opt out of their own per-control glass automatically through the
/// `insideButtonGroup` environment value. Drop `SymbolButton`, a `Menu` styled
/// with `mosaicGlassMenuContent()`, or any `mosaicGlassButtonStyle()` caller
/// directly inside `content`, and they render as plain icons or labels inside
/// the pill.
///
/// `spacing` controls the gap between controls. `.standard` matches the system
/// toolbar density. `.none` packs the controls against each other.
///
/// No-op on tvOS, which uses the system focus treatments.
public struct ButtonGroup<Content: View>: View {

    /// The gap between controls in the pill.
    public enum ContentSpacing {

        /// No gap. Use for controls that work as one unit.
        case none

        /// The system toolbar gap.
        case standard
    }

    private let contentSpacing: ContentSpacing

    #if os(iOS)
        private let customSurface: ((AnyView) -> AnyView)?
    #endif

    private let content: () -> Content

    #if os(iOS)
        /// - Parameters:
        ///   - spacing: The gap between controls. Defaults to `.standard`.
        ///   - content: The controls in the group.
        public init(
            spacing: ContentSpacing = .standard,
            @ViewBuilder content: @escaping () -> Content,
        ) {
            self.content = content
            self.customSurface = nil
            self.contentSpacing = spacing
        }

        /// - Parameters:
        ///   - spacing: The gap between controls. Defaults to `.standard`.
        ///   - glass: The pill's glass. Pass one on iOS 26 and later.
        ///   - content: The controls in the group.
        @available(iOS 26.0, *)
        public init(
            spacing: ContentSpacing = .standard,
            glass: Glass? = nil,
            @ViewBuilder content: @escaping () -> Content,
        ) {
            self.content = content
            self.customSurface = glass.map { glass in
                { view in AnyView(view.glassEffect(glass, in: Capsule())) }
            }
            self.contentSpacing = spacing
        }
    #else
        /// - Parameters:
        ///   - spacing: The gap between controls. Defaults to `.standard`.
        ///   - content: The controls in the group.
        public init(
            spacing: ContentSpacing = .standard,
            @ViewBuilder content: @escaping () -> Content,
        ) {
            self.content = content
            self.contentSpacing = spacing
        }
    #endif

    private var spacing: CGFloat {
        switch contentSpacing {
        case .none:
            0
        case .standard:
            #if os(iOS)
                // Controls carry their own 44pt width now, so the gap between them
                // stays small. The targets are what separate the glyphs.
                Platform.spacing(.xsmall)
            #else
                Platform.spacing(.small)
            #endif
        }
    }

    #if os(iOS)
        private var pill: some View {
            HStack(spacing: spacing) {
                content()
            }
            // Render any raw `Button` inside the group as borderless so we don't
            // get a nested glass surface inside the pill. `SymbolButton` + `mosaicButtonStyle`
            // already pick this up through the environment; this covers callers that pass plain
            // `Button`s directly, for example in a header.
            .buttonStyle(.borderless)
            // Match Apple's toolbar convention: body-size text and symbols. No
            // `imageScale` boost — SF Symbols inherit the body font height so the
            // pill reads as supporting chrome, not a headline-weight surface.
            .font(.body)
            // The pill is the hit target height, not the label height plus padding.
            // Controls inside the group give themselves a 44pt frame; a pill of
            // text-only controls still measures 44 because of this floor.
            .frame(minHeight: 44)
            .environment(\.insideButtonGroup, true)
            // Each control is 44 wide with its glyph centered, so the outer inset
            // only keeps the glyphs off the capsule edge.
            .mosaicPadding(.horizontal, .small)
        }
    #endif

    @ViewBuilder
    public var body: some View {
        #if os(iOS)
            if let customSurface {
                customSurface(AnyView(pill))
            } else {
                pill.mosaicGlassSurface(
                    .init(tint: PaletteStore.shared.current.glassRegularTint),
                    in: Capsule(),
                )
            }
        #else
            HStack(spacing: spacing) {
                content()
            }
        #endif
    }
}

#if DEBUG
    #Preview("Icon trio") {
        ButtonGroup {
            SymbolButton(.checkmark_circle, accessibilityLabel: "Select") {}
            SymbolButton(.document_on_document, accessibilityLabel: "Find duplicates") {}
            SymbolButton(.play_fill, accessibilityLabel: "Play all") {}
        }
        .padding()
        .background(Color.black)
        .preferredColorScheme(.dark)
    }

    #Preview("Sort group (menu + direction)") {
        ButtonGroup {
            Menu("Date Added") {
                Button("Date Added") {}
                Button("Title") {}
            }
            SymbolButton(.arrow_down, accessibilityLabel: "Sort direction") {}
        }
        .padding()
        .background(Color.black)
        .preferredColorScheme(.dark)
    }

    #Preview("Single button") {
        ButtonGroup {
            SymbolButton(.bookmark, accessibilityLabel: "Bookmark") {}
        }
        .padding()
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
#endif
