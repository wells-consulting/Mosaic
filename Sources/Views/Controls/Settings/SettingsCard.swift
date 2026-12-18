//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A styled card container for settings content.
///
/// Pass `interactive: true` when the card wraps a tappable row — it renders with a
/// Liquid Glass background on iOS 26 and later, and a tinted material on iOS 18
/// through 25. Pass `interactive: false` (the default) for display-only content
/// like data tables; it renders with the standard solid card fill on all platforms.
///
/// On tvOS the distinction has no effect — both variants use the solid fill.
///
/// ```swift
/// // Display container (plugins list, timing table, etc.)
/// SettingsCard {
///     ForEach(rows) { row in rowView(row) }
/// }
///
/// // Tappable row
/// SettingsCard(interactive: true) {
///     Button { ... } label: { ... }
///         .buttonStyle(.plain)
/// }
/// ```
public struct SettingsCard<Content: View>: View {

    // MARK: - Fields

    private let content: Content
    private let interactive: Bool

    @Environment(\.settingsSectionInForm) private var settingsSectionInForm

    // MARK: - Initializer

    /// - Parameters:
    ///   - interactive: Whether the card wraps a tappable row. Interactive
    ///     cards get a glass background on iOS.
    ///   - content: The card's content.
    public init(interactive: Bool = false, @ViewBuilder content: () -> Content) {
        self.interactive = interactive
        self.content = content()
    }

    // MARK: - Body

    @ViewBuilder
    public var body: some View {
        // In a Mac grouped form the row is already a card, so a card inside
        // it drew a box in a box
        if settingsSectionInForm {
            content
        } else {
            card
        }
    }

    @ViewBuilder
    private var card: some View {
        // A card is a card on every platform: the pane fill carries the visual
        // grouping. Native chrome keeps its identity through row height and
        // button style, not by erasing the card — content that isn't a padded
        // collection of rows (free-form text, progress bars, buttons) would
        // otherwise float with no separation on macOS.
        #if os(tvOS)
            let cornerRadius = Platform.cornerRadius(.large)
            let cardPadding = Platform.padding(.large)
        #elseif os(macOS)
            let cornerRadius = Platform.cornerRadius(.medium)
            let cardPadding = Platform.padding(.medium)
        #else
            let cornerRadius = Platform.cornerRadius(.medium)
            let cardPadding = Platform.padding(.large)
        #endif
        content
            .padding(cardPadding)
            .modifier(SettingsCardBackground(cornerRadius: cornerRadius, interactive: interactive))
    }
}

// MARK: - Background modifier

private struct SettingsCardBackground: ViewModifier {

    let cornerRadius: CGFloat
    let interactive: Bool

    func body(content: Content) -> some View {
        #if os(iOS)
            if interactive {
                content
                    .mosaicGlassSurface(
                        .init(isInteractive: true),
                        in: .rect(cornerRadius: cornerRadius, style: .continuous)
                    )
            } else {
                content
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(PaletteStore.shared.current.cardFill)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius).strokeBorder(
                            PaletteStore.shared.current.cardBorder,
                            lineWidth: 0.5
                        )
                    )
            }
        #else
            content
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(PaletteStore.shared.current.cardFill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius).strokeBorder(
                        PaletteStore.shared.current.cardBorder,
                        lineWidth: 0.5
                    )
                )
        #endif
    }
}
