//
// Mosaic – Michael's SwiftUI Toolkit
// Copyright 2025-2026 Wells Consulting.
//

import SwiftUI

/// Which settings container a semantic row is inside, so it can pick the
/// matching list or page layout.
enum SettingsRowFamily: Sendable {

    /// Inside a `SettingsList`.
    case list

    /// Inside a `SettingsPage`.
    case page
}

extension EnvironmentValues {

    /// Which settings container a semantic row is inside.
    @Entry var settingsRowFamily: SettingsRowFamily = .list
}
