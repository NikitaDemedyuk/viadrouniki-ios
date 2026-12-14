import SwiftUI

struct TripGalleryView: View {
    let urls: [URL]

    var body: some View {
        TabView(content: {
            ForEach(urls, id: \.self) { url in
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
            }
        })
        .tabViewStyle(.page)
        .frame(height: 280)
        .clipped()
        .overlay(alignment: .bottomTrailing) {
            HStack(spacing: Spacing.xxs) {
                Image(systemName: "photo")
                Text(verbatim: "\(urls.count) фото").lineLimit(1)
            }.font(.caption.weight(.semibold))
                .padding(.horizontal, Spacing.xs)
                .padding(.vertical, Spacing.xxs)
                .foregroundStyle(.primary)
                .background(
                    Color(.secondarySystemGroupedBackground).opacity(0.9),
                    in: RoundedRectangle(cornerRadius: Radius.chip)
                )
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
        URL(
            string: "https://api.viadrouniki.by/storage/trips/85/fEPGuBPAjv6yrTXrzF9vb6GsXL9PJPmelzexq7nD_mobile.jpg"
        )!,

        URL(string: "https://example.com/1.jpg")!,
        URL(
            string: "https://api.viadrouniki.by/storage/trips/191/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        )!
    ])
}
