@testable import Viadrouniki

final class InMemoryTripsStorage: TripsStorage {
    private(set) var trips: [Trip] = []
    var error: (any Error)?

    func loadTrips() async throws -> [Viadrouniki.Trip] {
        if let error {
            throw error
        }
        return trips
    }

    func replaceTrips(with trips: [Viadrouniki.Trip]) async throws {
        if let error {
            throw error
        }
        self.trips = trips
    }
}
