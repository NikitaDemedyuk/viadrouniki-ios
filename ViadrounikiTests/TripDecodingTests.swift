import Foundation
import Testing
@testable import Viadrouniki

private struct ListResponse: Decodable { let data: [Trip] }
private struct DetailResponse: Decodable { let data: Trip }

struct TripDecodingTests {
    @Test func decodesTripsList() throws {
        let data = try loadFixture("trips-list")
        let trips = try JSONDecoder.api.decode(ListResponse.self, from: data).data
        #expect(trips.count == 2)

        let trip = try #require(trips.first)
        #expect(trip.slug == "vedra-73")
        #expect(trip.user.name == "Дима Фил")
        #expect(trip.routeLengthKm == 400)
        #expect(trip.photos == nil)
        #expect(trip.attractions == nil)
    }

    @Test func decodesTripDetail() throws {
        let data = try loadFixture("trip-detail-edge")
        let trip = try JSONDecoder.api.decode(DetailResponse.self, from: data).data
        #expect(trip.tripDescription == "Vedra 73 trip around Belarus")

        let expectedStartDate: TimeInterval = 1_792_886_400.123
        #expect(abs(trip.startDate.timeIntervalSince1970 - expectedStartDate) < 0.001)

        let endDate = try #require(trip.endDate)
        let expectedEndDate: TimeInterval = 1_792_886_400.543
        #expect(abs(endDate.timeIntervalSince1970 - expectedEndDate) < 0.001)

        let attractions = try #require(trip.attractions)
        #expect(attractions.count == 7)

        let attraction = try #require(attractions.first)
        #expect(attraction.id == 723)
        #expect(attraction.pointId == 3643)
        #expect(attraction.name == "старт")
    }
}
