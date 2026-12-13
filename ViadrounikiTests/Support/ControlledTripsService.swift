@testable import Viadrouniki

final class ControlledTripsService: TripsService {
    private(set) var requestedSlugs: [String] = []
    private(set) var requestedPages: [Int] = []
    var resultsByPage: [Int: Result<Paginated<Trip>, any Error>] = [:]
    var tripResult: Result<Trip, any Error>?
    var tripsResult: Result<Paginated<Trip>, any Error>
    var holdsFirstPage = false
    private var heldContinuation: CheckedContinuation<Void, Never>?

    init(
        tripsResult: Result<Paginated<Trip>, any Error>,
        tripResult: Result<Trip, any Error>? = nil
    ) {
        self.tripsResult = tripsResult
        self.tripResult = tripResult
    }

    func fetchTrip(slug: String) async throws -> Trip {
        requestedSlugs.append(slug)

        guard let tripResult else {
            fatalError("tripResult is not set")
        }

        return try tripResult.get()
    }

    func fetchTrips(page: Int, sortOrder _: TripSortOrder) async throws -> Paginated<Trip> {
        requestedPages.append(page)

        let result = resultsByPage[page] ?? tripsResult

        if page == 1, holdsFirstPage {
            holdsFirstPage = false
            await withCheckedContinuation { continuation in
                heldContinuation = continuation
            }
        }

        return try result.get()
    }

    func releaseFirstPage() {
        heldContinuation?.resume()
        heldContinuation = nil
    }
}
