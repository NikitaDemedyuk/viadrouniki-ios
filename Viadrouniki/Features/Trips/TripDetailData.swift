import Foundation

nonisolated struct TripDetailData {
    let galleryURLs: [URL]

    init(trip: Trip) {
        if let photos = trip.photos, !photos.isEmpty {
            let mainPhotos = photos.filter(\.isMain)
            let otherPhotos = photos.filter { !$0.isMain }
                .sorted(by: { $0.sortOrder < $1.sortOrder })
            galleryURLs = (mainPhotos + otherPhotos).map(\.urlMobile)
        } else {
            galleryURLs = [trip.mainPhoto.urlMobile]
        }
    }
}
