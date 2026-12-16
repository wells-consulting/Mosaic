//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import CoreGraphics

/// Spacing for a themed `SettingsList`.
///
/// These values are only read on the Mac. The other platforms keep the
/// system's list spacing, which already works with palette-painted rows.
public struct SettingsMetrics: Sendable, Equatable {

    // MARK: - Fields

    /// The smallest a row can be.
    public var rowMinHeight: CGFloat

    /// Space above and below a row's content.
    public var rowVerticalInset: CGFloat

    /// Space before and after a row's content.
    public var rowHorizontalInset: CGFloat

    /// The smallest a section header can be. This sets the gap between sections.
    public var headingMinHeight: CGFloat

    // MARK: - Initializer

    public init(
        rowMinHeight: CGFloat,
        rowVerticalInset: CGFloat,
        rowHorizontalInset: CGFloat,
        headingMinHeight: CGFloat,
    ) {
        self.rowMinHeight = rowMinHeight
        self.rowVerticalInset = rowVerticalInset
        self.rowHorizontalInset = rowHorizontalInset
        self.headingMinHeight = headingMinHeight
    }

    // MARK: - Presets

    /// The grouped form's row and section heights.
    public static let standard = SettingsMetrics(
        rowMinHeight: 36,
        rowVerticalInset: 10,
        rowHorizontalInset: 16,
        headingMinHeight: 36,
    )

    /// Roomier rows and section gaps.
    public static let roomy = SettingsMetrics(
        rowMinHeight: 44,
        rowVerticalInset: 14,
        rowHorizontalInset: 16,
        headingMinHeight: 44,
    )
}
