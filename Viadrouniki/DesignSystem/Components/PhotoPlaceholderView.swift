import SwiftUI

struct PhotoPlaceholderView: View {
    var systemImageSize: CGFloat = 40

    var body: some View {
        ZStack {
            Color(.photoPlaceholder)
            Image(systemName: "photo").foregroundStyle(.white.opacity(0.6))
                .font(.system(size: systemImageSize))
                .accessibilityHidden(true)
        }
    }
}

#Preview("Light (Card placeholder)") {
    PhotoPlaceholderView().frame(height: 224)
}

#Preview("Dark (Card placeholder)") {
    PhotoPlaceholderView().frame(height: 224).preferredColorScheme(.dark)
}

#Preview("Light (Detail view placeholder)") {
    PhotoPlaceholderView().frame(height: 280)
}

#Preview("Dark (Detail view placeholder)") {
    PhotoPlaceholderView().frame(height: 280).preferredColorScheme(.dark)
}
