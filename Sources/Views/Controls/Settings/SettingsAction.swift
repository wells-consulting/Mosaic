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
///
/// On iOS a plain action row's title is drawn in the control accent, as in
/// iOS Settings. Options and rows with a chevron keep the label color.
///
/// On the Mac a list row is a push button inside the row, as in System
/// Settings, where clicking a whole row is for going somewhere. `subject`
/// labels the row with what the button acts on, and `button` is its verb:
///
///     SettingsAction("Delete Downloaded Scenes", subject: "Downloaded Scenes", button: "Delete…")
///
///     Downloaded Scenes          4.2 GB  [ Delete… ]
///
/// iOS and tvOS keep the title, which has to say the whole action. Without a
/// subject the detail leads the Mac row; without a button the title is the
/// button's. In ``SettingsButtons`` it's only the button, and a prominent one
/// is the Mac's default button. The tone doesn't otherwise color a Mac button: the confirmation a
/// destructive action opens carries the warning.
public struct SettingsAction: View {

    // MARK: - Tone

    /// How the title reads.
    public enum Tone: Sendable {

        /// The ordinary title color.
        case normal

        /// The accent color, for the one action a page exists to run. The
        /// Mac draws it as any other push button.
        case prominent

        /// The system red, for an action that removes something.
        case destructive
    }

    // MARK: - Fields

    @Environment(\.settingsRowFamily) private var rowFamily
    @Environment(\.settingsInButtons) private var isInButtons
    @Environment(\.isEnabled) private var isEnabledInEnvironment

    private let title: LocalizedStringKey
    private let subject: LocalizedStringKey?
    private let button: LocalizedStringKey?
    private let detail: String?
    private let tone: Tone
    private let isSelected: Bool

    // True when the row is one option of a list, picked or not. The Mac draws
    // every option the same way, so one of them can't turn into a button.
    // SettingsOption sets it.
    var isOption = false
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
    ///   - subject: On the Mac, the row's label: what the button acts on
    ///     ("Downloaded Scenes").
    ///   - button: On the Mac, the push button's verb ("Delete…"). The title
    ///     when it's missing.
    ///   - detail: The row's current state, trailing.
    ///   - tone: How the title reads.
    ///   - isSelected: On a page where the row picks one of a list, the
    ///     current pick, with a checkmark trailing. Use ``SettingsOption``
    ///     for every option of a list, so the Mac draws them all alike.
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
        subject: LocalizedStringKey? = nil,
        button: LocalizedStringKey? = nil,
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
        self.subject = subject
        self.button = button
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
    ///   - subject: On the Mac, the row's label.
    ///   - button: On the Mac, the push button's verb.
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
        subject: LocalizedStringKey? = nil,
        button: LocalizedStringKey? = nil,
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
            subject: subject,
            button: button,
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
                                .foregroundStyle(
                                    isEnabled && isEnabledInEnvironment ? titleColor : .secondary
                                )
                        }
                    }
                    if showsChevron {
                        Chevron()
                    }
                }
                .frame(maxWidth: .infinity)
            }
        #elseif os(macOS)
            if isInButtons {
                barButton
            } else if isOption || showsChevron {
                plainListRow
            } else {
                pushButtonListRow
            }
        #else
            plainListRow
        #endif
    }

    #if !os(tvOS)
        /// The whole row is the button: an iOS action, or a Mac row that picks
        /// one of a list or opens something.
        private var plainListRow: some View {
            Button(role: tone == .destructive ? .destructive : nil, action: action) {
                HStack(spacing: Platform.spacing(.small)) {
                    if let symbol {
                        Image(symbol)
                            .foregroundStyle(.secondary)
                    }
                    SettingsListRowContent(
                        title: Text(title).foregroundStyle(listTitleColor),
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
        }

        private var listTitleColor: Color {
            guard isEnabled, isEnabledInEnvironment else { return .secondary }
            #if os(iOS)
                if tone == .normal, !isOption, !isSelected, !showsChevron {
                    return PaletteStore.shared.current.accentControl
                }
            #endif
            return titleColor
        }
    #endif

    #if os(macOS)
        @ViewBuilder
        private var pushButtonListRow: some View {
            if let subject {
                LabeledContent {
                    pushButton(showsDetail: true)
                } label: {
                    macLabel(subject)
                }
            } else {
                HStack(spacing: Platform.spacing(.small)) {
                    if let detail {
                        Text(detail)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 12)
                    pushButton(showsDetail: false)
                }
            }
        }

        @ViewBuilder
        private var barButton: some View {
            if tone == .prominent {
                HStack(spacing: Platform.spacing(.small)) {
                    if showsProgress {
                        ProgressView()
                            .controlSize(.small)
                    }
                    Button(button ?? title, action: action)
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.defaultAction)
                        .disabled(!isEnabled)
                }
            } else {
                pushButton(showsDetail: false)
            }
        }

        private func macLabel(_ subject: LocalizedStringKey) -> some View {
            HStack(spacing: Platform.spacing(.small)) {
                if let symbol {
                    Image(symbol)
                        .foregroundStyle(.secondary)
                }
                Text(subject)
            }
        }

        private func pushButton(showsDetail: Bool) -> some View {
            HStack(spacing: Platform.spacing(.small)) {
                if showsDetail, let detail {
                    Text(detail)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if showsProgress {
                    ProgressView()
                        .controlSize(.small)
                }
                Button(button ?? title, role: tone == .destructive ? .destructive : nil, action: action)
                    .buttonStyle(.bordered)
                    // A bordered button draws its title in the tint, and the
                    // list tints its controls with the accent. A Mac push
                    // button's title is the label color.
                    .tint(.primary)
                    .disabled(!isEnabled)
            }
        }
    #endif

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
            listCopy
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

    // This row as a list row, for the page rows that look like one
    private var listCopy: SettingsAction {
        var row = SettingsAction(
            title,
            detail: detail,
            tone: tone,
            isSelected: isSelected,
            showsChevron: showsChevron,
            showsProgress: showsProgress,
            isEnabled: isEnabled,
            action: action,
        )
        row.isOption = isOption
        return row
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
                SettingsAction(
                    "Delete Downloaded Scenes",
                    subject: "Downloaded Scenes",
                    button: "Delete…",
                    detail: "4.2 GB",
                    tone: .destructive,
                ) {}
                SettingsAction("Loading", showsProgress: true) {}
            }
        }
    }

    #Preview("Action Colors") {
        SettingsList {
            SettingsListSection("Actions") {
                SettingsAction("Plain Action", detail: "Detail") {}
                SettingsAction("Destructive Action", tone: .destructive) {}
                SettingsAction("Prominent Action", tone: .prominent) {}
                SettingsAction("Chevron Action", showsChevron: true) {}
                SettingsOption("Selected Option", isSelected: true) {}
                SettingsAction("Disabled Action", isEnabled: false) {}
                SettingsAction("Environment Disabled Action") {}
                    .disabled(true)
            }
        }
    }
#endif
