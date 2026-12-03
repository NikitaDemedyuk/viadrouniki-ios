import Foundation

nonisolated protocol TripsService {
    func fetchTrip(slug: String) async throws -> Trip

    func fetchTrips(page: Int, sortOrder: TripSortOrder) async throws -> PageEnvelope<Trip>
}
