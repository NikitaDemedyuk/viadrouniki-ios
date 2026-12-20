import SwiftUI

struct TripGalleryView: View {
    let urls: [URL]

    var body: some View {
        TabView(content: {
            ForEach(urls, id: \.self) { url in
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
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
        })
        .tabViewStyle(.page)
        .frame(height: 280)
        .clipped()
        .overlay(alignment: .bottomTrailing) {
            MediaChip(systemImage: "photo", value: "\(urls.count) фото")
                .padding(.trailing, Spacing.md)
                .padding(.bottom, Spacing.sm)
        }
    }
}

#Preview {
    TripGalleryView(urls: [
        URL(
            string: "https://api.viadrouniki.by/storage/trips/91/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        )!,
        URL(string: "https://example.com/1.jpg")!,
        URL(
            string: "https://api.viadrouniki.by/storage/trips/85/fEPGuBPAjv6yrTXrzF9vb6GsXL9PJPmelzexq7nD_mobile.jpg"
        )!,
        URL(
            string: "https://api.viadrouniki.by/storage/trips/991/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        )!
    ])
}
