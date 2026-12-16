//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import Motley
import SwiftUI

/// A row that does something when tapped, without leaving the page.
///
/// Inside a `SettingsList` this is a list action row. Inside a `SettingsPage`
/// it uses the page's button or the destructive row. Use
/// `.destructive` when the action removes or erases something.
public struct SettingsAction: View {

    // MARK: - Tone

    /// How the title reads.
    public enum Tone: Sendable {

        /// The ordinary title color.
        case normal

        /// The accent color, for the one action a page exists to run.
        case prominent

        /// The system red, for an action that removes something.
        case destructive
    }

    // MARK: - Fields

    @Environment(\.settingsRowFamily) private var rowFamily

    private let title: LocalizedStringKey
    private let detail: String?
    private let tone: Tone
    private let isSelected: Bool
    private let showsChevron: Bool
    private let showsProgress: Bool
    private let isEnabled: Bool
    private let symbol: SFSymbol?
    private let alignment: Alignment
    private let keepsSymbol: Bool
    private let action: () -> Void

    // MARK: - Initializers

    /// - Parameters:
    ///   - title: The row's title.
    ///   - detail: The row's current state, trailing.
    ///   - tone: How the title reads.
    ///   - isSelected: On a page where the row picks one of a list, the
    ///     current pick, with a checkmark trailing.
    ///   - showsChevron: The row opens something, even though it isn't a
    ///     navigation push (a sheet, a picker).
    ///   - showsProgress: A spinner in place of the detail, for work running now.
    ///   - isEnabled: Whether the row runs its action.
    ///   - symbol: An icon before the title in a page row.
    ///   - alignment: How the label sits in a page row.
    ///   - keepsSymbol: Keep the icon on a narrow screen in a page row.
    ///   - action: What the row runs when tapped.
    public init(
        _ title: LocalizedStringKey,
        detail: String? = nil,
        tone: Tone = .normal,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        showsProgress: Bool = false,
        isEnabled: Bool = true,
        symbol: SFSymbol? = nil,
        alignment: Alignment = .center,
        keepsSymbol: Bool = false,
        action: @escaping () -> Void,
    ) {
        self.title = title
        self.detail = detail
        self.tone = tone
        self.isSelected = isSelected
        self.showsChevron = showsChevron
        self.showsProgress = showsProgress
        self.isEnabled = isEnabled
        self.symbol = symbol
        self.alignment = alignment
        self.keepsSymbol = keepsSymbol
        self.action = action
    }

    /// For a name that isn't a localization key: a product, a license.
    ///
    /// - Parameters:
    ///   - title: The row's title, as written.
    ///   - detail: The row's current state, trailing.
    ///   - tone: How the title reads.
    ///   - isSelected: The current pick, with a checkmark trailing.
    ///   - showsChevron: Whether the row opens something.
    ///   - showsProgress: A spinner in place of the detail.
    ///   - isEnabled: Whether the row runs its action.
    ///   - symbol: An icon before the title in a page row.
    ///   - alignment: How the label sits in a page row.
    ///   - keepsSymbol: Keep the icon on a narrow screen in a page row.
    ///   - action: What the row runs when tapped.
    public init(
        verbatim title: String,
        detail: String? = nil,
        tone: Tone = .normal,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        showsProgress: Bool = false,
        isEnabled: Bool = true,
        symbol: SFSymbol? = nil,
        alignment: Alignment = .center,
        keepsSymbol: Bool = false,
        action: @escaping () -> Void,
    ) {
        self.init(
            LocalizedStringKey(title),
            detail: detail,
            tone: tone,
            isSelected: isSelected,
            showsChevron: showsChevron,
            showsProgress: showsProgress,
            isEnabled: isEnabled,
            symbol: symbol,
            alignment: alignment,
            keepsSymbol: keepsSymbol,
            action: action,
        )
    }

    // MARK: - Body

    @ViewBuilder
    public var body: some View {
        switch rowFamily {
        case .list:
            listRow
        case .page:
            pageRow
        }
    }

    // MARK: - List row

    @ViewBuilder
    private var listRow: some View {
        #if os(tvOS)
            Button {
                guard isEnabled else { return }
                action()
            } label: {
                HStack(spacing: Platform.spacing(.small)) {
                    LabeledContent {
                        listValueContent
                    } label: {
                        HStack(spacing: Platform.spacing(.small)) {
                            if let symbol {
                                Image(symbol)
                                    .foregroundStyle(.secondary)
                            }
                            Text(title)
                                .foregroundStyle(isEnabled ? titleColor : .secondary)
                        }
                    }
                    if showsChevron {
                        Chevron()
                    }
                }
                .frame(maxWidth: .infinity)
            }
        #else
            Button(role: tone == .destructive ? .destructive : nil, action: action) {
                HStack(spacing: Platform.spacing(.small)) {
                    if let symbol {
                        Image(symbol)
                            .foregroundStyle(.secondary)
                    }
                    SettingsListRowContent(
                        title: Text(title).foregroundStyle(titleColor),
                        detail: detail,
                    )
                    if showsProgress {
                        ProgressView()
                    }
                    if isSelected {
                        Image(.checkmark)
                            .foregroundStyle(PaletteStore.shared.current.accentLabel)
                    }
                    if showsChevron {
                        Image(.chevron_right)
                            .imageScale(.small)
                            .foregroundStyle(.tertiary)
                    }
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .listRowBackground(PaletteStore.shared.current.cardFill)
            .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
            .disabled(!isEnabled)
        #endif
    }

    #if os(tvOS)
        private var listValueContent: some View {
            HStack(spacing: 6) {
                if showsProgress {
                    ProgressView()
                } else if let detail {
                    Text(detail)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if isSelected {
                    Image(.checkmark)
                        .imageScale(.small)
                        .foregroundStyle(PaletteStore.shared.current.accentLabel)
                }
            }
        }
    #endif

    // MARK: - Page row

    @ViewBuilder
    private var pageRow: some View {
        if tone == .destructive {
            destructivePageRow
        } else if showsProgress || isSelected || tone == .prominent {
            SettingsAction(
                title,
                detail: detail,
                tone: tone,
                isSelected: isSelected,
                showsChevron: showsChevron,
                showsProgress: showsProgress,
                isEnabled: isEnabled,
                action: action,
            )
            .environment(\.settingsRowFamily, .list)
        } else {
            SettingsRowButton(
                title,
                symbol: symbol,
                value: .fixed(detail),
                chevron: showsChevron,
                alignment: alignment,
                keepsSymbol: keepsSymbol,
            ) {
                guard isEnabled else { return }
                action()
            }
            .disabled(!isEnabled)
        }
    }

    private var destructivePageRow: some View {
        Button(role: .destructive, action: action) {
            HStack(spacing: Platform.spacing(.small)) {
                Text(title)
                    .foregroundStyle(.red)
                Spacer(minLength: 12)
                if let detail {
                    Text(detail)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .contentShape(.rect)
        }
        .modifier(SettingsDestructivePageChrome())
        .disabled(!isEnabled)
    }

    // MARK: - Helpers

    private var titleColor: Color {
        switch tone {
        case .normal:
            .primary
        case .prominent:
            PaletteStore.shared.current.accentLabel
        case .destructive:
            .red
        }
    }
}

private struct SettingsDestructivePageChrome: ViewModifier {

    @ViewBuilder
    func body(content: Content) -> some View {
        #if os(tvOS)
            content
        #elseif os(iOS)
            content
                .buttonStyle(.plain)
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #else
            content
                .listRowBackground(PaletteStore.shared.current.cardFill)
                .listRowSeparatorTint(PaletteStore.shared.current.cardBorder)
        #endif
    }
}

#if DEBUG
    #Preview {
        SettingsList {
            SettingsListSection("Actions") {
                SettingsAction("Clear Cache", detail: "1.2 GB") {}
                SettingsAction("Delete All", tone: .destructive) {}
                SettingsAction("Loading", showsProgress: true) {}
            }
        }
    }
#endif
