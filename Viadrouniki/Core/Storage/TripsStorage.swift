import Foundation

nonisolated protocol TripsStorage {
    func loadTrips() async throws -> [Trip]

    func replaceTrips(with trips: [Trip]) async throws
}
