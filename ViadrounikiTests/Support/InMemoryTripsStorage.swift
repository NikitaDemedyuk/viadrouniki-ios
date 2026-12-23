@testable import Viadrouniki

final class InMemoryTripsStorage: TripsStorage {
    private(set) var trips: [Trip] = []

    func loadTrips() async throws -> [Viadrouniki.Trip] {
        trips
    }

    func replaceTrips(with trips: [Viadrouniki.Trip]) async throws {
        self.trips = trips
    }
}
