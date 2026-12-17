import SwiftUI

struct TripPointsView: View {
    let attractions: [Attraction]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(verbatim: "Точки маршрута").font(.title3).fontWeight(.semibold)

            VStack(spacing: 0) {
                ForEach(Array(attractions.enumerated()), id: \.element.number) { index, row in
                    if index > 0 {
                        Divider()
                    }

                    HStack(spacing: Spacing.sm) {
                        Text(row.number).font(.footnote.weight(.semibold)).frame(
                            width: 28,
                            height: 28
                        ).foregroundStyle(Color(.onAccentContainer)).background(
                            Color(.accentContainer),
                            in: Circle()
                        )

                        VStack(alignment: .leading, spacing: 0) {
                            Text(verbatim: row.title).font(.body).lineLimit(1)
                            if let subtitle = row.subtitle {
                                Text(verbatim: subtitle).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }.padding(.horizontal, Spacing.md)
                        .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                }
            }.background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: Radius.card)
            )
        }
    }
}

#Preview {
    TripPointsView(attractions: [
        Attraction(number: "1", title: "старт", subtitle: "АЗС"),
        Attraction(number: "2", title: "Усадьба Селянок", subtitle: "Усадьба"),
        Attraction(number: "3", title: "Ветряная мельница", subtitle: "Памятник"),
        Attraction(number: "4", title: "Костел Святой троицы", subtitle: "Костел"),
        Attraction(number: "5", title: "гора Маяковая", subtitle: "Природный памятник"),
        Attraction(number: "6", title: "Усадьба Ромеров", subtitle: "Замок"),
        Attraction(number: "7", title: "Аэродром Хожева", subtitle: "Музей")
    ]).padding().background(.gray)
}
