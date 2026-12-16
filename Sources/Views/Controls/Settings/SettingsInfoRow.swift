//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A read-only row in a settings list.
@available(*, deprecated, message: "Use SettingsInfo instead.")
public struct SettingsInfoRow<Content: View>: View {

    // MARK: - Fields

    private let content: Content
    private let density: SettingsRowButton.Density

    // MARK: - Initializer

    /// - Parameters:
    ///   - content: What the row shows.
    ///   - density: How much room the row takes. A card uses `.compact`.
    public init(
        density: SettingsRowButton.Density = .regular,
        @ViewBuilder content: () -> Content,
    ) {
        self.content = content()
        self.density = density
    }

    // MARK: - Body

    public var body: some View {
        SettingsInfo(density: density) {
            content
        }
    }
}
