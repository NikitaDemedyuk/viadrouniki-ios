import Foundation
import Testing
@testable import Viadrouniki

struct CoreDataTripsStorageTests {
    @Test func savesAndReadsTrips() async throws {
        let data = try loadFixture("trips-list")
        let trips = try JSONDecoder.api.decode(Paginated<Trip>.self, from: data).data
        let storage = CoreDataTripsStorage(inMemory: true)
        try await storage.replaceTrips(with: trips)
        let localTrips = try await storage.loadTrips()
        #expect(localTrips.count == trips.count)
        #expect(localTrips == trips)
    }
}
