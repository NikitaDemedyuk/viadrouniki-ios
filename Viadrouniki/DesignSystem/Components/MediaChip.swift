import SwiftUI

/// Translucent chip over a photo: date, point count, photo counter.
struct MediaChip: View {
    let systemImage: String
    let value: String

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            Image(systemName: systemImage)
            Text(verbatim: value).lineLimit(1)
        }.font(.caption.weight(.semibold))
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, Spacing.xxs)
            .foregroundStyle(.primary)
            .background(
                Color(.secondarySystemGroupedBackground).opacity(0.9),
                in: RoundedRectangle(cornerRadius: Radius.chip)
            )
    }
}

#Preview("Light chip") {
    MediaChip(systemImage: "mappin", value: "7")
        .padding()
        .background(.gray)
}

#Preview("Dark chip") {
    MediaChip(systemImage: "mappin", value: "7")
        .padding()
        .background(.gray)
        .preferredColorScheme(.dark)
}

#Preview("Long text inside chip") {
    MediaChip(systemImage: "calendar", value: "12 июн. 2026 г. – 14 июн. 2026 г.")
        .padding()
        .background(.gray)
        .preferredColorScheme(.dark)
}
