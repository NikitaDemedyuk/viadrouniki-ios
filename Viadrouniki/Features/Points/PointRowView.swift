import SwiftUI

struct PointRowView: View {
    let point: Point

    var body: some View {
        HStack(spacing: Spacing.sm) {
            PhotoPlaceholderView(systemImageSize: 20)
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: Radius.thumbnail))
            VStack(alignment: .leading) {
                Text(point.name)
                if let type = point.type {
                    Text(type.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
