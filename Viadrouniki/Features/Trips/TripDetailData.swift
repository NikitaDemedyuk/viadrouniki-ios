import Foundation

nonisolated struct TripDetailData {
    let galleryURLs: [URL]
    let statusText: String?
    let dateText: String
    let stats: [Stat]
    let attractions: [Attraction]
    let organizerName: String
    let organizerInitials: String
    let placeholderAttractions: [Attraction]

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

        attractions = (trip.attractions ?? [])
            .sorted { $0.sortOrder < $1.sortOrder }
            .enumerated()
            .map { Attraction(
                number: "\($0.offset + 1)",
                title: $0.element.name,
                subtitle: $0.element.type?.name
            ) }

        organizerName = trip.user.name
        organizerInitials = String([trip.user.firstName, trip.user.lastName].compactMap(\.first))
            .uppercased()

        if trip.attractions == nil {
            placeholderAttractions = (0 ..< trip.attractionsCount).map { index in
                Attraction(
                    number: "\(index)",
                    title: "\(index) title",
                    subtitle: "\(index) subtitle"
                )
            }
        } else {
            placeholderAttractions = []
        }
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

nonisolated struct Attraction: Equatable {
    let number: String
    let title: String
    let subtitle: String?
}
