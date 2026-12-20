import Foundation

nonisolated struct TripCardData {
    let title: String
    let subtitle: String?
    let pointsCount: Int
    let dateText: String
    let imageURL: URL

    init(trip: Trip) {
        title = trip.title
        subtitle = TripCardData.makeSubtitle(
            subtitle: trip.subtitle,
            routeLengthKm: trip.routeLengthKm
        )
        pointsCount = trip.attractionsCount
        dateText = TripCardData.makeDateText(startDate: trip.startDate, endDate: trip.endDate)
        imageURL = trip.mainPhoto.urlMobile
    }

    init(
        title: String,
        subtitle: String?,
        pointsCount: Int,
        dateText: String,
        imageURL: URL
    ) {
        self.title = title
        self.subtitle = subtitle
        self.pointsCount = pointsCount
        self.dateText = dateText
        self.imageURL = imageURL
    }

    private static func makeFormattedDate(
        date: Date,
        locale: Locale,
        timeZone: TimeZone
    ) -> String {
        date.formatted(Date.FormatStyle(
            date: .abbreviated,
            time: .omitted,
            locale: locale,
            timeZone: timeZone
        ))
    }

    static func makeSubtitle(subtitle: String, routeLengthKm: Int?) -> String? {
        if !subtitle.isEmpty {
            return subtitle
        }

        guard let routeLengthKm else {
            return nil
        }

        return "\(routeLengthKm) км"
    }

    static func makeDateText(
        startDate: Date,
        endDate: Date?,
        locale: Locale = .current,
        timeZone: TimeZone = .gmt
    ) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let formattedStart = TripCardData.makeFormattedDate(
            date: startDate,
            locale: locale,
            timeZone: timeZone
        )

        guard let endDate else {
            return formattedStart
        }

        if calendar.isDate(startDate, inSameDayAs: endDate) {
            return formattedStart
        }

        let formattedEnd = TripCardData.makeFormattedDate(
            date: endDate,
            locale: locale,
            timeZone: timeZone
        )

        return "\(formattedStart) – \(formattedEnd)"
    }

    static let placeholder = TripCardData(
        title: "Вёдра №73",
        subtitle: "Подзаголовок",
        pointsCount: 7,
        dateText: "12 июн. 2026 г.",
        imageURL: URL(
            string: "https://api.viadrouniki.by/storage/trips/91/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        )!
    )
}
