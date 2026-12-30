import SwiftUI

struct ErrorBanner: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "exclamationmark.circle").foregroundStyle(Color("error"))
            Text(verbatim: message)
                .frame(maxWidth: .infinity, alignment: .leading)
                .font(.subheadline)
            Button("Retry") {
                onRetry()
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: Radius.card)
        )
    }
}

#Preview("Light") {
    ErrorBanner(message: "Something went wrong") {}
        .padding()
        .background(Color(.systemGroupedBackground))
}

#Preview("Dark") {
    ErrorBanner(message: "Something went wrong") {}
        .padding()
        .background(Color(.systemGroupedBackground))
        .preferredColorScheme(.dark)
}
