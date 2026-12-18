import Foundation
import Testing
@testable import Viadrouniki

@MainActor
struct TripDetailViewModelTests {
    let error = APIError.server(
        status: 500,
        code: nil,
        message: "Boom"
    )

    private func makeTripPage(fixture name: String) throws -> Single<Trip> {
        let data = try loadFixture(name)
        return try JSONDecoder.api.decode(Single<Trip>.self, from: data)
    }

    private func makeTripsPage(fixture name: String) throws -> Paginated<Trip> {
        let data = try loadFixture(name)
        return try JSONDecoder.api.decode(Paginated<Trip>.self, from: data)
    }

    @Test func loadFetchesFullTripBySlug() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let fullTrip = try makeTripPage(fixture: "trip-detail")
        let listTrip = try #require(trips.data.first)
        let service = ControlledTripsService(
            tripsResult: .success(trips),
            tripResult: .success(fullTrip.data)
        )

        let viewModel = TripDetailViewModel(
            slug: listTrip.slug,
            preview: listTrip,
            service: service
        )

        guard case .idle = viewModel.state else {
            Issue.record("Expected .idle")
            return
        }
        #expect(viewModel.trip == listTrip)
        #expect(viewModel.trip?.photos == nil)

        await viewModel.load()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(content == fullTrip.data)
        #expect(viewModel.trip == fullTrip.data)
        #expect(viewModel.trip?.photos != nil)
        #expect(viewModel.trip?.attractions != nil)
        #expect(service.requestedSlugs == [listTrip.slug])
    }

    @Test func loadFailureKeepsPreviewAndSetsFailedState() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let listTrip = try #require(trips.data.first)
        let service = ControlledTripsService(
            tripsResult: .success(trips),
            tripResult: .failure(error)
        )

        let viewModel = TripDetailViewModel(
            slug: listTrip.slug,
            preview: listTrip,
            service: service
        )

        guard case .idle = viewModel.state else {
            Issue.record("Expected .idle")
            return
        }
        #expect(viewModel.trip == listTrip)
        #expect(viewModel.trip?.photos == nil)
        #expect(viewModel.loadError == nil)

        await viewModel.load()

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }
        #expect(viewModel.trip == listTrip)
        #expect(service.requestedSlugs == [listTrip.slug])
        #expect(viewModel.loadError == LoadError(error))
    }

    @Test func retryAfterFailureLoadsFullTrip() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let fullTrip = try makeTripPage(fixture: "trip-detail")
        let listTrip = try #require(trips.data.first)
        let service = ControlledTripsService(
            tripsResult: .success(trips),
            tripResult: .failure(error)
        )

        let viewModel = TripDetailViewModel(
            slug: listTrip.slug,
            preview: listTrip,
            service: service
        )

        guard case .idle = viewModel.state else {
            Issue.record("Expected .idle")
            return
        }
        #expect(viewModel.trip == listTrip)
        #expect(viewModel.loadError == nil)

        await viewModel.load()

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }

        service.tripResult = .success(fullTrip.data)
        await viewModel.load()

        guard case .loaded = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(viewModel.trip == fullTrip.data)
        #expect(viewModel.loadError == nil)
        #expect(service.requestedSlugs == [listTrip.slug, listTrip.slug])
        #expect(viewModel.trip?.photos != nil)
        #expect(viewModel.trip?.attractions != nil)
    }

    @Test func loadCancellationReturnsToIdle() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let listTrip = try #require(trips.data.first)
        let service = ControlledTripsService(
            tripsResult: .success(trips),
            tripResult: .failure(CancellationError())
        )
        let viewModel = TripDetailViewModel(
            slug: listTrip.slug,
            preview: listTrip,
            service: service
        )

        await viewModel.load()

        guard case .idle = viewModel.state else {
            Issue.record("Expected .idle")
            return
        }
        #expect(viewModel.trip == listTrip)
        #expect(service.requestedSlugs == [listTrip.slug])
    }

    @Test func pointsLoadingIsTrueBeforeLoadAndFalseAfterSuccess() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let fullTrip = try makeTripPage(fixture: "trip-detail")
        let listTrip = try #require(trips.data.first)
        let service = ControlledTripsService(
            tripsResult: .success(trips),
            tripResult: .success(fullTrip.data)
        )
        let viewModel = TripDetailViewModel(
            slug: listTrip.slug,
            preview: listTrip,
            service: service
        )
        #expect(viewModel.isPointsLoading)

        await viewModel.load()
        #expect(!viewModel.isPointsLoading)
    }

    @Test func pointsLoadingIsTrueBeforeLoadAndFalseAfterFailure() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let listTrip = try #require(trips.data.first)
        let service = ControlledTripsService(
            tripsResult: .success(trips),
            tripResult: .failure(error)
        )
        let viewModel = TripDetailViewModel(
            slug: listTrip.slug,
            preview: listTrip,
            service: service
        )
        #expect(viewModel.isPointsLoading)

        await viewModel.load()
        #expect(!viewModel.isPointsLoading)
    }
}
