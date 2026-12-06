//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A section in a `SettingsList`.
///
/// This is a native `Section`, so the list draws the heading and the footer.
/// Leave the heading in sentence case; the system handles the rest.
public struct SettingsListSection<Content: View, Header: View, Footer: View>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey?
    private let verbatimTitle: String?
    private let content: Content
    private let header: Header
    private let footer: Footer

    // MARK: - Initializers

    /// A section with no heading.
    public init(@ViewBuilder content: () -> Content)
    where Header == EmptyView, Footer == EmptyView {
        self.title = nil
        self.verbatimTitle = nil
        self.content = content()
        self.header = EmptyView()
        self.footer = EmptyView()
    }

    /// A section with a title.
    public init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content)
    where Header == EmptyView, Footer == EmptyView {
        self.title = title
        self.verbatimTitle = nil
        self.content = content()
        self.header = EmptyView()
        self.footer = EmptyView()
    }

    /// A section with a title and a footer.
    public init(
        _ title: LocalizedStringKey,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer,
    ) where Header == EmptyView {
        self.title = title
        self.verbatimTitle = nil
        self.content = content()
        self.header = EmptyView()
        self.footer = footer()
    }

    /// A section whose title isn't a localization key.
    public init(verbatim title: String, @ViewBuilder content: () -> Content)
    where Header == EmptyView, Footer == EmptyView {
        self.title = nil
        self.verbatimTitle = title
        self.content = content()
        self.header = EmptyView()
        self.footer = EmptyView()
    }

    /// A section whose title isn't a localization key, with a footer.
    public init(
        verbatim title: String,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer,
    ) where Header == EmptyView {
        self.title = nil
        self.verbatimTitle = title
        self.content = content()
        self.header = EmptyView()
        self.footer = footer()
    }

    /// A section with a custom header.
    public init(
        @ViewBuilder content: () -> Content,
        @ViewBuilder header: () -> Header,
    ) where Footer == EmptyView {
        self.title = nil
        self.verbatimTitle = nil
        self.content = content()
        self.header = header()
        self.footer = EmptyView()
    }

    /// A section with a custom header and footer.
    public init(
        @ViewBuilder content: () -> Content,
        @ViewBuilder header: () -> Header,
        @ViewBuilder footer: () -> Footer,
    ) {
        self.title = nil
        self.verbatimTitle = nil
        self.content = content()
        self.header = header()
        self.footer = footer()
    }

    // MARK: - Body

    public var body: some View {
        Section {
            content
        } header: {
            if let title {
                Text(title)
            } else if let verbatimTitle {
                Text(verbatim: verbatimTitle)
            } else {
                header
            }
        } footer: {
            footer
        }
    }
}

#if DEBUG
    #Preview {
        SettingsList {
            SettingsListSection("Playback") {
                SettingsListToggleRow("Include Previews", isOn: .constant(true))
            } footer: {
                Text("A frame from the next scene plays while you browse.")
            }
        }
    }
#endif
