import Foundation
import Testing
@testable import Viadrouniki

struct TripDetailDataTests {
    private func makeTrip(photos: [Photo]?) throws -> Trip {
        let data = try loadFixture("trip-detail")
        let base = try JSONDecoder.api.decode(Single<Trip>.self, from: data).data

        return Trip(
            id: base.id,
            title: base.title,
            subtitle: base.subtitle,
            number: base.number,
            slug: base.slug,
            tripDescription: base.tripDescription,
            routeLengthKm: base.routeLengthKm,
            startDate: base.startDate,
            endDate: base.endDate,
            meetingPoint: base.meetingPoint,
            meetingTime: base.meetingTime,
            status: base.status,
            currentParticipants: base.currentParticipants,
            attractionsCount: base.attractionsCount,
            user: base.user,
            mainPhoto: base.mainPhoto,
            photos: photos,
            attractions: base.attractions
        )
    }

    private func makePhoto(name: String, sortOrder: Int, isMain: Bool = false) -> Photo {
        Photo(
            id: sortOrder,
            mediaId: sortOrder,
            url: URL(string: "https://example.com/\(name)_desktop.jpg")!,
            urlMobile: URL(string: "https://example.com/\(name)_mobile.jpg")!,
            alt: nil,
            isMain: isMain,
            sortOrder: sortOrder
        )
    }

    @Test func galleryURLsAreSortedBySortOrder() throws {
        let a = makePhoto(name: "a", sortOrder: 2)
        let b = makePhoto(name: "b", sortOrder: 0)
        let c = makePhoto(name: "c", sortOrder: 1)

        let trip = try makeTrip(photos: [a, b, c])
        let tripDetailData = TripDetailData(trip: trip)
        #expect(tripDetailData.galleryURLs == [b.urlMobile, c.urlMobile, a.urlMobile])
    }

    @Test func galleryURLsFallBackToMainPhotoWhenPhotosIsNil() throws {
        let trip = try makeTrip(photos: nil)
        let tripDetailData = TripDetailData(trip: trip)
        #expect(tripDetailData.galleryURLs == [trip.mainPhoto.urlMobile])
    }

    @Test func galleryURLsFallBackToMainPhotoWhenPhotosIsEmpty() throws {
        let trip = try makeTrip(photos: [])
        let tripDetailData = TripDetailData(trip: trip)
        #expect(tripDetailData.galleryURLs == [trip.mainPhoto.urlMobile])
    }

    @Test func galleryURLsPutMainPhotoFirst() throws {
        let a = makePhoto(name: "a", sortOrder: 2, isMain: true)
        let b = makePhoto(name: "b", sortOrder: 1)
        let c = makePhoto(name: "c", sortOrder: 0)

        let trip = try makeTrip(photos: [a, b, c])
        let tripDetailData = TripDetailData(trip: trip)
        #expect(tripDetailData.galleryURLs == [a.urlMobile, c.urlMobile, b.urlMobile])
    }
}
