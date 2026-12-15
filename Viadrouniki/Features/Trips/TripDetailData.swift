import Foundation

nonisolated struct TripDetailData {
    let galleryURLs: [URL]
    let statusText: String?
    let dateText: String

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
