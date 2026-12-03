import Foundation

nonisolated struct MockTripsService: TripsService {
    enum Behavior {
        case success
        case failure(APIError)
        case loading
    }

    var behavior: Behavior = .success
    var delay: Duration = .zero

    private func load<T: Decodable>(_ name: String) throws -> T {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            fatalError("Missing fixture: \(name)")
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder.api.decode(T.self, from: data)
    }

    private func applyBehavior() async throws {
        try await Task.sleep(for: delay)

        switch behavior {
        case .success:
            break
        case let .failure(error):
            throw error
        case .loading:
            try await Task.sleep(for: .seconds(3600))
            throw CancellationError()
        }
    }

    func fetchTrip(slug _: String) async throws -> Trip {
        try await applyBehavior()
        let response: DataEnvelope<Trip> = try load("trip-detail")
        return response.data
    }

    func fetchTrips(page _: Int, sortOrder _: TripSortOrder) async throws -> PageEnvelope<Trip> {
        try await applyBehavior()
        return try load("trips-list")
    }
}
