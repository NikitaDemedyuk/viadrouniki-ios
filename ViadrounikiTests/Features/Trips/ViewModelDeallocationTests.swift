import Foundation
import Testing
@testable import Viadrouniki

@MainActor
struct ViewModelDeallocationTests {
    private func makeTripsPage(fixture name: String) throws -> Paginated<Trip> {
        let data = try loadFixture(name)
        return try JSONDecoder.api.decode(Paginated<Trip>.self, from: data)
    }

    private func makeTripPage(fixture name: String) throws -> Single<Trip> {
        let data = try loadFixture(name)
        return try JSONDecoder.api.decode(Single<Trip>.self, from: data)
    }

    @Test func tripsViewModelIsDeallocatedAfterLoad() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let service = ControlledTripsService(tripsResult: .success(trips))
        await expectDeallocated {
            TripsViewModel(service: service)
        } after: {
            await $0.loadFirstPage()
        }
    }

    @Test func tripDetailViewModelIsDeallocatedAfterLoad() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let fullTrip = try makeTripPage(fixture: "trip-detail")
        let listTrip = try #require(trips.data.first)
        let service = ControlledTripsService(
            tripsResult: .success(trips),
            tripResult: .success(fullTrip.data)
        )

        await expectDeallocated { TripDetailViewModel(
            slug: listTrip.slug,
            preview: listTrip,
            service: service
        ) } after: {
            await $0.load()
        }
    }
}
