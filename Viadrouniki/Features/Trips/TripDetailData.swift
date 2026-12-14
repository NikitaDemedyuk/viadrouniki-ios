import Foundation

nonisolated struct TripDetailData {
    let galleryURLs: [URL]

    init(trip: Trip) {
        if let photos = trip.photos, !photos.isEmpty {
            galleryURLs = photos.sorted { $0.sortOrder < $1.sortOrder }.map(\.urlMobile)
        } else {
            galleryURLs = [trip.mainPhoto.urlMobile]
        }
    }
}
