import Foundation
import Testing
@testable import Viadrouniki

struct TripDetailDataTests {
    private func makeTrip(
        photos: [Photo]?,
        status: TripStatus = .unknown,
        routeLengthKm: Int? = 400,
        withoutAttractions: Bool = false,
        attractions: [TripAttraction]? = nil,
        attractionsCount: Int? = nil,
        user: TripOrganizer? = nil
    ) throws -> Trip {
        let data = try loadFixture("trip-detail")
        let base = try JSONDecoder.api.decode(Single<Trip>.self, from: data).data

        return Trip(
            id: base.id,
            title: base.title,
            subtitle: base.subtitle,
            number: base.number,
            slug: base.slug,
            tripDescription: base.tripDescription,
            routeLengthKm: routeLengthKm,
            startDate: base.startDate,
            endDate: base.endDate,
            meetingPoint: base.meetingPoint,
            meetingTime: base.meetingTime,
            status: status,
            currentParticipants: base.currentParticipants,
            attractionsCount: attractionsCount ?? base.attractionsCount,
            user: user ?? base.user,
            mainPhoto: base.mainPhoto,
            photos: photos,
            attractions: withoutAttractions ? nil : (attractions ?? base.attractions)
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

    private func makeAttraction(
        name: String,
        sortOrder: Int,
        typeName: String? = nil
    ) -> TripAttraction {
        TripAttraction(
            id: sortOrder,
            pointId: sortOrder,
            name: name,
            slug: name,
            latitude: 0,
            longitude: 0,
            sortOrder: sortOrder,
            type: typeName.map { AttractionType(name: $0) }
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

    @Test func expectedCompletedTripStatus() throws {
        let trip = try makeTrip(photos: nil, status: .completed)
        let tripDetailData = TripDetailData(trip: trip)
        #expect(tripDetailData.statusText == "Завершён")
    }

    @Test func expectedUnknownTripStatus() throws {
        let trip = try makeTrip(photos: nil, status: .unknown)
        let tripDetailData = TripDetailData(trip: trip)
        #expect(tripDetailData.statusText == nil)
    }

    @Test func startDateEndDateWithMeetingTimeAreFormatted() {
        let startDate = Date(timeIntervalSince1970: 1_792_886_400)
        let endDate = Date(timeIntervalSince1970: 1_793_059_200)
        let meetingTime = "09:00:00"
        let text = TripDetailData.makeDateText(
            startDate: startDate,
            endDate: endDate,
            meetingTime: meetingTime,
            locale: Locale(identifier: "ru_RU")
        )
        #expect(text.normalizingWhitespace == "25 окт. 2026 г. – 27 окт. 2026 г. · сбор в 09:00")
    }

    @Test func startDateEndDateWithoutMeetingTimeAreFormatted() {
        let startDate = Date(timeIntervalSince1970: 1_792_886_400)
        let endDate = Date(timeIntervalSince1970: 1_793_059_200)
        let text = TripDetailData.makeDateText(
            startDate: startDate,
            endDate: endDate,
            meetingTime: "",
            locale: Locale(identifier: "ru_RU")
        )
        #expect(text.normalizingWhitespace == "25 окт. 2026 г. – 27 окт. 2026 г.")
    }

    @Test func startDateEndDateWithMeetingTimeOfTwoPartsAreFormatted() {
        let startDate = Date(timeIntervalSince1970: 1_792_886_400)
        let endDate = Date(timeIntervalSince1970: 1_793_059_200)
        let text = TripDetailData.makeDateText(
            startDate: startDate,
            endDate: endDate,
            meetingTime: "09:00",
            locale: Locale(identifier: "ru_RU")
        )
        #expect(text.normalizingWhitespace == "25 окт. 2026 г. – 27 окт. 2026 г. · сбор в 09:00")
    }

    @Test func statRouteLengthKmPointsAndNumberOfParticipants() throws {
        let trip = try makeTrip(photos: [])
        let data = TripDetailData(trip: trip)
        #expect(data.stats == [
            Stat(value: "400", title: "км"),
            Stat(value: "7", title: "точек"),
            Stat(value: "19", title: "участников")
        ])
    }

    @Test func statPointsAndNumberOfParticipantsWithoutRouteLengthKm() throws {
        let trip = try makeTrip(photos: [], routeLengthKm: nil)
        let data = TripDetailData(trip: trip)
        #expect(data.stats == [
            Stat(value: "7", title: "точек"),
            Stat(value: "19", title: "участников")
        ])
    }

    @Test func statPointsFallBackToAttractionsCountWhenAttractionsAreNil() throws {
        let trip = try makeTrip(photos: [], withoutAttractions: true)
        let data = TripDetailData(trip: trip)
        #expect(data.stats == [
            Stat(value: "400", title: "км"),
            Stat(value: "7", title: "точек"),
            Stat(value: "19", title: "участников")
        ])
    }

    @Test func statPointsKeepAttractionsLengthInsteadOfAttractionsCount() throws {
        let trip = try makeTrip(photos: [], withoutAttractions: true, attractionsCount: 5)
        let data = TripDetailData(trip: trip)
        #expect(data.stats == [
            Stat(value: "400", title: "км"),
            Stat(value: "5", title: "точек"),
            Stat(value: "19", title: "участников")
        ])
    }

    @Test func attractionsAreNumberedFromOneWithTitleAndType() throws {
        let trip = try makeTrip(photos: [])
        let data = TripDetailData(trip: trip)
        #expect(data.attractions == [
            Attraction(number: "1", title: "старт", subtitle: "АЗС"),
            Attraction(number: "2", title: "Усадьба Селянок", subtitle: "Усадьба"),
            Attraction(number: "3", title: "Ветряная мельница", subtitle: "Памятник"),
            Attraction(number: "4", title: "Костел Святой троицы", subtitle: "Костел"),
            Attraction(number: "5", title: "гора Маяковая", subtitle: "Природный памятник"),
            Attraction(number: "6", title: "Усадьба Ромеров", subtitle: "Замок"),
            Attraction(number: "7", title: "Аэродром Хожева", subtitle: "Музей")
        ])
    }

    @Test func attractionsAreSortedBySortOrder() throws {
        let trip = try makeTrip(
            photos: [],
            attractions: [
                makeAttraction(name: "c", sortOrder: 2, typeName: "Костел"),
                makeAttraction(name: "a", sortOrder: 0),
                makeAttraction(name: "b", sortOrder: 1)
            ]
        )
        let data = TripDetailData(trip: trip)
        #expect(data.attractions == [
            Attraction(number: "1", title: "a", subtitle: nil),
            Attraction(number: "2", title: "b", subtitle: nil),
            Attraction(number: "3", title: "c", subtitle: "Костел")
        ])
    }

    @Test func organizerInitialsAreFirstLettersOfFirstAndLastName() throws {
        let trip = try makeTrip(photos: [])
        let data = TripDetailData(trip: trip)
        #expect(data.organizerInitials == "ДФ")
    }

    @Test func organizerNameIsAsExpected() throws {
        let trip = try makeTrip(photos: [])
        let data = TripDetailData(trip: trip)
        #expect(data.organizerName == "Дима Фил")
    }

    @Test func organizerInitialsAreFirstLetterOfFirstNameOnly() throws {
        let trip = try makeTrip(
            photos: [],
            user: TripOrganizer(
                id: 1,
                name: "Дима",
                firstName: "Дима",
                lastName: "",
                instagram: nil
            )
        )
        let data = TripDetailData(trip: trip)
        #expect(data.organizerInitials == "Д")
    }

    @Test func organizerInitialsAreFirstLetterOfLastNameOnly() throws {
        let trip = try makeTrip(
            photos: [],
            user: TripOrganizer(id: 1, name: "Фил", firstName: "", lastName: "Фил", instagram: nil)
        )
        let data = TripDetailData(trip: trip)
        #expect(data.organizerInitials == "Ф")
    }

    @Test func placeholderAttractionsIsEqualAttractionsCount() throws {
        let trip = try makeTrip(
            photos: [],
            withoutAttractions: true,
            attractionsCount: 3
        )
        let data = TripDetailData(trip: trip)
        #expect(data.placeholderAttractions.count == 3)
    }

    @Test func placeholderAttractionsAreEmptyWhenAttractionsLoaded() throws {
        let trip = try makeTrip(
            photos: [],
            attractionsCount: 3
        )
        let data = TripDetailData(trip: trip)
        #expect(data.placeholderAttractions.isEmpty)
    }
}
