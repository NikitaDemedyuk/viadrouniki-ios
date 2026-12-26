import SwiftUI

nonisolated enum AppTheme: String {
    case light
    case dark
    case system

    var colorScheme: ColorScheme? {
        switch self {
        case .light:
            .light
        case .dark:
            .dark
        case .system:
            nil
        }
    }
}
