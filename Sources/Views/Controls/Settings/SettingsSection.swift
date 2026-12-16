//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// A labeled group of settings rows.
///
/// Wraps a `SettingsSectionLabel` and its content rows in a `VStack` with consistent
/// spacing. Use this instead of writing `VStack { SettingsSectionLabel(...); row1; row2 }`
/// directly — it guarantees every section has the same visual rhythm.
///
/// ```swift
/// SettingsSection("Cache") {
///     clearImageCacheButton
///     rebuildSearchIndexButton
/// }
/// ```
///
/// Pass a footer when the group needs a line under its rows:
///
/// ```swift
/// SettingsSection("Cache") {
///     clearImageCacheButton
/// } footer: {
///     Text("Clearing the cache doesn't remove downloaded scenes.")
/// }
/// ```
///
/// On macOS the rows are a plain stack, not a `List`. A list inside the
/// page's scroll view has no height of its own, and `.sidebar` is a navigation
/// style rather than a settings one. Use ``SettingsList`` when the container
/// should supply the row chrome, or ``SettingsPage`` for the custom page. On
/// macOS ``SettingsStyle`` chooses between the system form and palette rows.
///
/// The page supplies the gap between sections, so the first section needs
/// nothing special.
public struct SettingsSection<Content: View, Footer: View>: View {

    // MARK: - Fields

    private let title: LocalizedStringKey?
    private let verbatimTitle: String?
    private let content: Content
    private let footer: Footer
    private let showsFooter: Bool

    // MARK: - Initializers

    /// A section with no heading.
    public init(@ViewBuilder content: () -> Content) where Footer == EmptyView {
        self.title = nil
        self.verbatimTitle = nil
        self.content = content()
        self.footer = EmptyView()
        self.showsFooter = false
    }

    /// - Parameters:
    ///   - title: The section heading.
    ///   - content: The rows in the section.
    public init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) where Footer == EmptyView {
        self.title = title
        self.verbatimTitle = nil
        self.content = content()
        self.footer = EmptyView()
        self.showsFooter = false
    }

    /// - Parameters:
    ///   - title: The section heading, as written.
    ///   - content: The rows in the section.
    public init(verbatim title: String, @ViewBuilder content: () -> Content) where Footer == EmptyView {
        self.title = nil
        self.verbatimTitle = title
        self.content = content()
        self.footer = EmptyView()
        self.showsFooter = false
    }

    /// A section with no heading and a footer.
    public init(
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer,
    ) {
        self.title = nil
        self.verbatimTitle = nil
        self.content = content()
        self.footer = footer()
        self.showsFooter = true
    }

    /// - Parameters:
    ///   - title: The section heading.
    ///   - content: The rows in the section.
    ///   - footer: The line under the rows.
    public init(
        _ title: LocalizedStringKey,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer,
    ) {
        self.title = title
        self.verbatimTitle = nil
        self.content = content()
        self.footer = footer()
        self.showsFooter = true
    }

    /// - Parameters:
    ///   - title: The section heading, as written.
    ///   - content: The rows in the section.
    ///   - footer: The line under the rows.
    public init(
        verbatim title: String,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer,
    ) {
        self.title = nil
        self.verbatimTitle = title
        self.content = content()
        self.footer = footer()
        self.showsFooter = true
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: Platform.spacing(.settingsItem)) {
            if let title {
                SettingsSectionLabel(title)
                    .mosaicPadding(.bottom, .settingsSectionBottom)
            } else if let verbatimTitle {
                SettingsSectionLabel(verbatim: verbatimTitle)
                    .mosaicPadding(.bottom, .settingsSectionBottom)
            }
            content
            if showsFooter {
                footer
                    .mosaicFont(.settingsFootnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .mosaicPadding(.top, .settingsSectionBottom)
            }
        }
    }
}

#if DEBUG
    #Preview("Native") {
        VStack(alignment: .leading, spacing: 0) {
            SettingsSection("Section Title") {
                SettingsMenu {
                    SettingsRowButton("Home", symbol: .house) {}
                    SettingsRowButton("Maintenance", symbol: .wrench_and_screwdriver) {}
                }
            } footer: {
                Text("A line under the rows.")
            }
            .buttonStyle(.mosaic(.neutral(.prominent)))
            .mosaicSettingsContentInsetPadding()
        }
        .padding(32)
        .preferredColorScheme(.dark)
    }
#endif
