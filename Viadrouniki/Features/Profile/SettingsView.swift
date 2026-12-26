import SwiftUI

struct SettingsView: View {
    @AppStorage(AppTheme.storageKey) private var appTheme = AppTheme.system

    var body: some View {
        List {
            Section("Theme") {
                Picker("Theme", selection: $appTheme) {
                    ForEach(AppTheme.allCases, id: \.self) { theme in
                        Text(theme.title).tag(theme)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    SettingsView()
}
