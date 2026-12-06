//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

#if os(iOS)

    import SwiftUI

    /// Lays out a settings row's title and trailing detail. At accessibility
    /// sizes the detail moves under the title so neither is squeezed into half
    /// a row.
    struct SettingsListRowContent: View {

        // MARK: - Fields

        private let title: Text
        private let detail: String?

        // MARK: - Environment

        @Environment(\.dynamicTypeSize) private var dynamicTypeSize

        // MARK: - Initializer

        init(title: Text, detail: String?) {
            self.title = title
            self.detail = detail
        }

        // MARK: - Body

        var body: some View {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Platform.spacing(.xsmall)) {
                    title
                    detailText
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: Platform.spacing(.small)) {
                    title
                    Spacer(minLength: 12)
                    detailText
                }
            }
        }

        // MARK: - Subviews

        @ViewBuilder
        private var detailText: some View {
            if let detail {
                Text(detail)
                    .foregroundStyle(.secondary)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
            }
        }
    }

#endif
