import SwiftUI

struct TripCardView: View {
    let data: TripCardData

    @Environment(\.redactionReasons) private var redactionReasons

    var body: some View {
        Color.clear.frame(height: 224).overlay {
            if redactionReasons.contains(.placeholder) {
                Color.gray.opacity(0.3)
            } else {
                AsyncImage(url: data.imageURL) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            Color.gray.opacity(0.5)
                            ProgressView()
                        }
                    case let .success(image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        PhotoPlaceholderView()
                    @unknown default:
                        PhotoPlaceholderView()
                    }
                }
            }
        }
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
                MediaChip(systemImage: "calendar", value: data.dateText)
                MediaChip(systemImage: "mappin", value: "\(data.pointsCount)")
            }.padding(Spacing.sm)
        })
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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

#Preview("Wide image") {
    let tripCardData = TripCardData(
        title: "Вёдра №65",
        subtitle: "Вольны мельнік, Костел Святого Георгия, Костел Святого Станислава",
        pointsCount: 7,
        dateText: "12 июн. 2026 г.",
        imageURL: URL(
            string: "https://api.viadrouniki.by/storage/trips/82/AvFeqQZl1lTlD5155DWD0AydmU6TfkdxSV4A7FlL_mobile.jpg"
        )!
    )
    TripCardView(data: tripCardData)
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

#Preview("Broken image") {
    let tripCardData = TripCardData(
        title: "Вольны мельнік, Костел Святого Георгия, Костел Святого Станислава",
        subtitle: "Подзаголовок",
        pointsCount: 7,
        dateText: "12 июн. 2026 г.",
        imageURL: URL(
            string: "https://api.viadrouniki.by/storage/trips/991/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        )!
    )
    TripCardView(data: tripCardData)
}

#Preview("Loading") {
    TripCardView(data: .placeholder).redacted(reason: .placeholder)
}
