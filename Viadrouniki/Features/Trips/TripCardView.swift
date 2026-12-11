import SwiftUI

struct TripCardView: View {
    let data: TripCardData

    var body: some View {
        AsyncImage(url: data.imageURL) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            ZStack {
                Color.gray.opacity(0.5)
                ProgressView()
            }
        }
        .frame(height: 224)
        .overlay(alignment: .bottomLeading, content: {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(
                    colors: [.clear, .black.opacity(0.7)],
                    startPoint: .center,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: data.title).font(.headline).lineLimit(2)

                    if let subtitle = data.subtitle {
                        Text(verbatim: subtitle).font(.subheadline)
                    }
                }.foregroundStyle(.white).padding(Spacing.md)
            }
        })
        .overlay(alignment: .topLeading, content: {
            HStack(spacing: Spacing.xs) {
                TripChip(systemImage: "calendar", value: data.dateText)
                TripChip(systemImage: "mappin", value: "\(data.pointsCount)")
            }.padding(Spacing.sm)
        })
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

private struct TripChip: View {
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

private extension TripCardData {
    static let preview = TripCardData(
        title: "Вёдра №73",
        subtitle: "Подзаголовок",
        pointsCount: 7,
        dateText: "12 июн. 2026 г.",
        imageURL: URL(
            string: "https://api.viadrouniki.by/storage/trips/91/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        )!
    )
}

#Preview("Light") {
    TripCardView(data: .preview)
}

#Preview("Dark") {
    TripCardView(data: .preview).preferredColorScheme(.dark)
}

#Preview("Large font") {
    let tripCardData = TripCardData(
        title: "Вольны мельнік, Костел Святого Георгия, Костел Святого Станислава",
        subtitle: "Подзаголовок",
        pointsCount: 7,
        dateText: "12 июн. 2026 г.",
        imageURL: URL(
            string: "https://api.viadrouniki.by/storage/trips/91/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        )!
    )
    TripCardView(data: tripCardData).dynamicTypeSize(.accessibility5)
}

#Preview("Invalid URL") {
    let tripCardData = TripCardData(
        title: "Вольны мельнік, Костел Святого Георгия, Костел Святого Станислава",
        subtitle: "Подзаголовок",
        pointsCount: 7,
        dateText: "12 июн. 2026 г.",
        imageURL: URL(string: "https://invalid.example/none.jpg")!
    )
    TripCardView(data: tripCardData)
}
