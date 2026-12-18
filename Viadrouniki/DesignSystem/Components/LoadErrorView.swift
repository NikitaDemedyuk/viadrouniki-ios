import SwiftUI

struct LoadErrorView: View {
    let title: LocalizedStringKey
    let message: String
    let onRetry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: "exclamationmark.triangle")
        } description: {
            Text(verbatim: message)
        } actions: {
            Button("Retry") {
                onRetry()
            }
            .buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
        }
    }
}

#Preview("Light") {
    LoadErrorView(
        title: "Couldn't load trips",
        message: "Check your internet connection and try again.",
        onRetry: {}
    )
}

#Preview("Dark") {
    LoadErrorView(
        title: "Couldn't load trips",
        message: "Check your internet connection and try again.",
        onRetry: {}
    ).preferredColorScheme(.dark)
}
