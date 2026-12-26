import SwiftUI
import Testing
@testable import Viadrouniki

struct AppThemeTests {
    @Test func systemThemeHasNoColorScheme() {
        let theme = AppTheme.system
        #expect(theme.colorScheme == nil)
    }

    @Test func lightThemeHasLightColorScheme() {
        let theme = AppTheme.light
        #expect(theme.colorScheme == .light)
    }

    @Test func darkThemeHasDarkColorScheme() {
        let theme = AppTheme.dark
        #expect(theme.colorScheme == .dark)
    }
}
