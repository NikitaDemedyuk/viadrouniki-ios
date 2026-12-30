import SwiftUI

struct PointRowView: View {
    let point: Point

    @Environment(\.redactionReasons) private var redactionReasons

    var body: some View {
        HStack(spacing: Spacing.sm) {
            pointRowViewImage
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: Radius.thumbnail))
            VStack(alignment: .leading) {
                Text(point.name)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(1)
                if let subtitle = PointRowData.makeSubtitle(
                    typeName: point.type?.name,
                    tripsCount: point.tripsCount,
                    address: point.address
                ) {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }

    @ViewBuilder
    private var pointRowViewImage: some View {
        if redactionReasons.contains(.placeholder) {
            Color.gray.opacity(0.3)
        } else {
            if let mainPhoto = point.mainPhoto {
                AsyncImage(url: mainPhoto.urlMobile) { phase in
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
                        photoPlaceholder
                    @unknown default:
                        photoPlaceholder
                    }
                }
            } else {
                photoPlaceholder
            }
        }
    }

    private var photoPlaceholder: some View {
        PhotoPlaceholderView(systemImageSize: 20)
    }
}

#Preview("Light") {
    List {
        PointRowView(point: Point.preview)
    }
}

#Preview("Dark") {
    List {
        PointRowView(point: Point.preview)
            .preferredColorScheme(.dark)
    }
}

#Preview("Light (Without main photo)") {
    List {
        PointRowView(point: Point.previewWithoutMainPhoto)
    }
}

#Preview("Dark (Without main photo)") {
    List {
        PointRowView(point: Point.previewWithoutMainPhoto)
            .preferredColorScheme(.dark)
    }
}

#Preview("Placeholder (Light)") {
    List {
        PointRowView(point: Point.placeholder)
            .redacted(reason: .placeholder)
    }
}

#Preview("Placeholder (Dark)") {
    List {
        PointRowView(point: Point.placeholder)
            .redacted(reason: .placeholder)
            .preferredColorScheme(.dark)
    }
}

private extension Point {
    static let preview = Point(
        id: 1369,
        name: "Зубр",
        slug: "zubr",
        type: AttractionType(name: "Памятник"),
        address: "Петковичи, Барановичский район, Брестская область",
        shortDescription: "Скульптура зубра у дороги",
        pointDescription: "",
        latitude: 53.29961,
        longitude: 26.368282,
        mainPhoto: MainPhoto(
            id: 1946,
            url: URL(
                string: "https://api.viadrouniki.by/storage/attractions/globustut_1369_upm6zYpc_desktop.jpg"
            )!,
            urlMobile: URL(
                string: "https://api.viadrouniki.by/storage/attractions/globustut_1369_upm6zYpc_mobile.jpg"
            )!,
            alt: nil
        ),
        tripsCount: 2
    )

    static let previewWithoutMainPhoto = Point(
        id: 1369,
        name: "Зубр",
        slug: "zubr",
        type: AttractionType(name: "Памятник"),
        address: "Петковичи, Барановичский район, Брестская область",
        shortDescription: "Скульптура зубра у дороги",
        pointDescription: "",
        latitude: 53.29961,
        longitude: 26.368282,
        mainPhoto: nil,
        tripsCount: 0
    )
}
