import Foundation

nonisolated protocol TripsStorage {
    func getTrips() async throws -> [Trip]

    func replaceTrips(with trips: [Trip]) async throws
}
