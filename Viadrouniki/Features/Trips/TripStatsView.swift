import SwiftUI

struct TripStatsView: View {
    let stats: [Stat]

    var body: some View {
        HStack(spacing: 0) {
            // id by title: labels within one card are unique (set by TripDetailData), and the order
            // is fixed
            ForEach(Array(stats.enumerated()), id: \.element.title) { index, stat in
                HStack(spacing: 0) {
                    if index > 0 {
                        Divider()
                    }

                    VStack {
                        Text(verbatim: stat.value).font(.title3).fontWeight(.semibold)
                        Text(verbatim: stat.title).font(.caption).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity)
                }
            }
        }.padding(.vertical, 14).fixedSize(horizontal: false, vertical: true)
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: Radius.card)
            )
    }
}

#Preview("Три цифры") {
    TripStatsView(stats: [
        Stat(value: "400", title: "км"),
        Stat(value: "5", title: "точек"),
        Stat(value: "19", title: "участников")
    ]).padding().background(.gray)
}

#Preview("Без км") {
    TripStatsView(stats: [
        Stat(value: "5", title: "точек"),
        Stat(value: "19", title: "участников")
    ]).padding().background(.gray)
}
