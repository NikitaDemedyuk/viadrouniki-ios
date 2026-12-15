import Foundation

nonisolated struct TripDetailData {
    let galleryURLs: [URL]
    let statusText: String?
    let dateText: String
    let stats: [Stat]

    init(trip: Trip) {
        if let photos = trip.photos, !photos.isEmpty {
            let mainPhotos = photos.filter(\.isMain)
            let otherPhotos = photos.filter { !$0.isMain }
                .sorted(by: { $0.sortOrder < $1.sortOrder })
            galleryURLs = (mainPhotos + otherPhotos).map(\.urlMobile)
        } else {
            galleryURLs = [trip.mainPhoto.urlMobile]
        }
        switch trip.status {
        case .completed:
            statusText = "Завершён"
        case .unknown:
            statusText = nil
        }
        dateText = TripDetailData.makeDateText(
            startDate: trip.startDate,
            endDate: trip.endDate,
            meetingTime: trip.meetingTime
        )
        var stats: [Stat] = []

        if let routeLengthKm = trip.routeLengthKm {
            stats.append(Stat(value: "\(routeLengthKm)", title: "км"))
        }

        stats.append(Stat(
            value: "\(trip.attractions?.count ?? trip.attractionsCount)",
            title: "точек"
        ))
        stats.append(Stat(value: "\(trip.currentParticipants)", title: "участников"))
        self.stats = stats
    }

    static func makeDateText(
        startDate: Date,
        endDate: Date?,
        meetingTime: String,
        locale: Locale = .current
    ) -> String {
        let date = TripCardData.makeDateText(startDate: startDate, endDate: endDate, locale: locale)
        let time = meetingTime.split(separator: ":").prefix(2)

        if time.count == 2 {
            return "\(date) · сбор в \(time.joined(separator: ":"))"

        } else {
            return date
        }
    }
}

nonisolated struct Stat: Equatable {
    let value: String
    let title: String
}
