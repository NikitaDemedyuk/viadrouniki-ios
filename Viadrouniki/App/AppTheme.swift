import SwiftUI

nonisolated enum AppTheme: String, CaseIterable {
    case system
    case light
    case dark

    static let storageKey = "appTheme"

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            nil
        case .light:
            .light
        case .dark:
            .dark
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .system:
            "System"
        case .light:
            "Light"
        case .dark:
            "Dark"
        }
    }
}
