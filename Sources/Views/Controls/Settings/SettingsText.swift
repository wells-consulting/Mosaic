//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A row with its title and a text field for the value. On tvOS one press on
/// the field opens the keyboard.
///
/// The field draws its own capsule beside the title. That is the cost of
/// getting one press without a UIKit first responder; the system rows in the
/// Settings app don't have it.
public struct SettingsText: View {

    // MARK: - Types

    /// What the row holds, which decides its keyboard and corrections.
    public enum Input {
        case text
        case identifier
        case url
        case number
        case secret

        #if os(iOS) || os(tvOS)
            var keyboard: UIKeyboardType {
                switch self {
                case .url: .URL
                case .number: .numberPad
                case .text, .identifier, .secret: .default
                }
            }
        #endif
    }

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
        LabeledContent(title) {
            Group {
                switch input {
                case .secret:
                    SecureField(title, text: $text, prompt: prompt)
                        .mosaicSettingsFieldStyle()
                case .text:
                    TextField(title, text: $text, prompt: prompt)
                        .mosaicSettingsFieldStyle()
                case .identifier, .url, .number:
                    TextField(title, text: $text, prompt: prompt)
                        .mosaicSettingsFieldStyle()
                        #if os(iOS) || os(tvOS)
                            .keyboardType(input.keyboard)
                        #endif
                        .autocorrectionDisabled()
                        #if os(iOS) || os(tvOS)
                            .textInputAutocapitalization(.never)
                        #endif
                }
            }
            #if os(tvOS)
                // Without a font, the field drops to 17pt when the keyboard
                // closes and the row shrinks. Body matches the row's title;
                // headline is larger, and cut off a placeholder as long as
                // the title.
                .font(.body)
            #endif
            // Each field sizes to its title otherwise, so the capsules
            // start at different places. A share of the list's width
            // lines them up in both hosts, whose columns differ.
            .containerRelativeFrame(.horizontal, alignment: .trailing) { width, _ in
                width * Self.fieldShare
            }
        }
    }

    // MARK: - Helpers

    // The Mac shows the title inside an empty field too, next to the same
    // title on the left. Other platforms keep it, as their only hint.
    private var prompt: Text? {
        #if os(macOS)
            Text(verbatim: "")
        #else
            nil
        #endif
    }

    /// The share of the list's width a text field takes.
    private static let fieldShare = 0.6
}

#if DEBUG
    #Preview {
        @Previewable @State var text = "Name"
        SettingsList {
            SettingsListSection("Server") {
                SettingsText("Name", text: $text)
            }
        }
    }
#endif
