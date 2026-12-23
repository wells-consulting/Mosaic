//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI
import Testing

@testable import Mosaic

/// A filled button keeps its dark fill in light mode, where `.primary` is
/// black, so its label has to be white in both.
@MainActor
struct ButtonAppearanceTests {

    @Test func filledButtonsHaveWhiteLabels() {
        let filled: [ButtonAppearance] = [.cancel, .destructive, .tinted(.indigo)]

        for appearance in filled {
            #expect(appearance.labelColor(disabled: false) == .white)
        }
    }

    @Test func neutralButtonsUseThePalettesLabel() {
        let label = PaletteStore.shared.current.neutralLabel

        #expect(ButtonAppearance.neutral(.regular).labelColor(disabled: false) == label)
        #expect(ButtonAppearance.neutral(.prominent).labelColor(disabled: false) == label)
    }

    @Test func disabledButtonsAreDimmed() {
        #expect(ButtonAppearance.destructive.labelColor(disabled: true) != .white)
    }
}
