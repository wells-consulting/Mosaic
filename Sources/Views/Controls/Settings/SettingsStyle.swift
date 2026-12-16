//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

/// How a settings list gets its row chrome and spacing.
public enum SettingsStyle: Sendable, Equatable {

    /// The platform's own list or form spacing.
    ///
    /// On the Mac this is a grouped `Form`. Its spacing comes from the system,
    /// but it ignores `.listRowBackground`, so the rows use the system fill.
    case system

    /// Palette-painted rows with spacing from `SettingsMetrics`.
    ///
    /// On the Mac this is an inset `List`, because a grouped `Form` ignores
    /// `.listRowBackground`. The row heights and insets are ours to set.
    case themed
}
