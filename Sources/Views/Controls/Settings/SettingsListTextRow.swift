//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A list row with its title and a text field for the value.
@available(*, deprecated, message: "Use SettingsText instead.")
public struct SettingsListTextRow: View {

    // MARK: - Types

    /// What the row holds, which decides its keyboard and corrections.
    public typealias Input = SettingsText.Input

    // MARK: - Fields

    private let title: LocalizedStringKey
    private let input: Input
    @Binding private var text: String

    // MARK: - Initializer

    /// - Parameters:
    ///   - title: The row's title.
    ///   - text: The value.
    ///   - input: What the keyboard and corrections should be.
    public init(
        _ title: LocalizedStringKey,
        text: Binding<String>,
        input: Input = .text,
    ) {
        self.title = title
        self.input = input
        self._text = text
    }

    /// For a title that isn't a localization key: a server, a product.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - text: The value.
    ///   - input: What the keyboard and corrections should be.
    public init(
        verbatim title: String,
        text: Binding<String>,
        input: Input = .text,
    ) {
        self.init(LocalizedStringKey(title), text: text, input: input)
    }

    // MARK: - Body

    public var body: some View {
        SettingsText(title, text: $text, input: input)
    }
}
