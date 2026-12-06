//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// The parts of a glass surface we can describe before iOS 26.
struct GlassSurfaceStyle {
    var tint: Color?
    var isInteractive = false
}

extension GlassSurfaceStyle {

    @available(iOS 26.0, macOS 26.0, tvOS 26.0, *)
    var glass: Glass {
        let base = tint.map { Glass.regular.tint($0) } ?? .regular
        return isInteractive ? base.interactive() : base
    }
}

extension View {

    /// Puts the view on a glass surface in `shape`.
    func mosaicGlassSurface<S: InsettableShape>(
        _ style: GlassSurfaceStyle,
        in shape: S,
    ) -> some View {
        modifier(MosaicGlassSurfaceModifier(style: style, shape: shape))
    }

    /// Puts the view on a glass surface with the system's default shape.
    func mosaicGlassSurface(_ style: GlassSurfaceStyle) -> some View {
        modifier(MosaicDefaultGlassSurfaceModifier(style: style))
    }

    /// Dims the view on press before iOS 26, where Glass did it for us.
    func mosaicGlassPressFeedback(_ isPressed: Bool) -> some View {
        modifier(MosaicGlassPressFeedbackModifier(isPressed: isPressed))
    }
}

private struct MosaicGlassSurfaceModifier<S: InsettableShape>: ViewModifier {

    let style: GlassSurfaceStyle
    let shape: S

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, *) {
            content.glassEffect(style.glass, in: shape)
        } else {
            content.background {
                GlassFallback(style: style, shape: shape)
            }
        }
    }
}

private struct MosaicDefaultGlassSurfaceModifier: ViewModifier {

    let style: GlassSurfaceStyle

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, *) {
            content.glassEffect(style.glass)
        } else {
            content.background {
                GlassFallback(style: style, shape: Capsule())
            }
        }
    }
}

private struct MosaicGlassPressFeedbackModifier: ViewModifier {

    let isPressed: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, *) {
            content
        } else {
            content
                .opacity(isPressed ? 0.75 : 1)
                .animation(.easeOut(duration: 0.12), value: isPressed)
        }
    }
}

private struct GlassFallback<S: InsettableShape>: View {

    let style: GlassSurfaceStyle
    let shape: S

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        ZStack {
            shape.fill(fill)
            if let tint = style.tint {
                shape.fill(tint)
            }
            shape.strokeBorder(PaletteStore.shared.current.cardBorder, lineWidth: 0.5)
        }
    }

    private var fill: AnyShapeStyle {
        reduceTransparency
            ? AnyShapeStyle(PaletteStore.shared.current.cardFill)
            : AnyShapeStyle(.regularMaterial)
    }
}

#if DEBUG
    #Preview("Glass fallback") {
        HStack(spacing: 16) {
            GlassFallback(style: .init(), shape: Capsule())
                .frame(width: 120, height: 48)
            GlassFallback(style: .init(tint: .green.opacity(0.25)), shape: Capsule())
                .frame(width: 120, height: 48)
        }
        .padding()
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
#endif
