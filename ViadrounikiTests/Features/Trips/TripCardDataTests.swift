import Foundation
import Testing
@testable import Viadrouniki

struct TripCardDataTests {
    private func loadFirstTripFromTripsList() throws -> Trip {
        let data = try loadFixture("trips-list")
        let trips = try JSONDecoder.api.decode(Paginated<Trip>.self, from: data).data
        return try #require(trips.first)
    }

    @Test func initCopiesTitleFromTrip() throws {
        let trip = try loadFirstTripFromTripsList()
        let tripCardData = TripCardData(trip: trip)
        #expect(tripCardData.title == trip.title)
    }

    @Test func initCopiesPointsCountFromTrip() throws {
        let trip = try loadFirstTripFromTripsList()
        let tripCardData = TripCardData(trip: trip)
        #expect(tripCardData.pointsCount == trip.attractionsCount)
    }

    @Test func nonEmptySubtitleIsReturnedAsIs() {
        #expect(TripCardData
            .makeSubtitle(subtitle: "Вёдра, Мир, Несвиж", routeLengthKm: 420) ==
            "Вёдра, Мир, Несвиж")
    }

    @Test func emptySubtitleFallsBackToRouteLength() {
        #expect(TripCardData.makeSubtitle(subtitle: "", routeLengthKm: 420) == "420 км")
    }

    @Test func emptySubtitleWithoutRouteLengthIsNil() {
        #expect(TripCardData.makeSubtitle(subtitle: "", routeLengthKm: nil) == nil)
    }

    @Test func initBuildsSubtitleFromTripRouteLength() throws {
        let trip = try loadFirstTripFromTripsList()
        let tripCardData = TripCardData(trip: trip)
        #expect(tripCardData.subtitle == "400 км")
    }

    @Test func singleDateIsFormattedAbbreviatedInRussian() {
        let startDate = Date(timeIntervalSince1970: 1_792_886_400)
        let text = TripCardData.makeDateText(
            startDate: startDate,
            endDate: nil,
            locale: Locale(identifier: "ru_RU"),
            timeZone: .gmt
        )
        #expect(text.normalizingWhitespace == "25 окт. 2026 г.")
    }

    @Test func startDateEndDateAreFormattedAbbreviatedInRussian() {
        let startDate = Date(timeIntervalSince1970: 1_792_886_400)
        let endDate = Date(timeIntervalSince1970: 1_793_059_200)
        let text = TripCardData.makeDateText(
            startDate: startDate,
            endDate: endDate,
            locale: Locale(identifier: "ru_RU"),
            timeZone: .gmt
        )
        #expect(text.normalizingWhitespace == "25 окт. 2026 г. – 27 окт. 2026 г.")
    }

    @Test func mainPhotoCheck() throws {
        let trip = try loadFirstTripFromTripsList()
        let tripCardData = TripCardData(trip: trip)
        #expect(tripCardData.imageURL == trip.mainPhoto.urlMobile)
    }
}
