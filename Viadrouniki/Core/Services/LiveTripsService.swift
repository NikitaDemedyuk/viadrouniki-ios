import Foundation

nonisolated struct LiveTripsService: TripsService {
    let httpClient: HTTPClient

    private static let locale = "ru"
    private static let perPage = 18
    private static let sortBy = "start_date"

    func fetchTrip(slug: String) async throws -> Trip {
        let response: DataEnvelope<Trip> = try await httpClient
            .get(Endpoint(path: "trips/slug/\(slug)"))

        return response.data
    }

    func fetchTrips(page: Int, sortOrder: TripSortOrder) async throws -> PageEnvelope<Trip> {
        try await httpClient.get(Endpoint(
            path: "trips",
            queryParameters: [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "sort_order", value: sortOrder.rawValue),
                URLQueryItem(name: "locale", value: Self.locale),
                URLQueryItem(name: "sort_by", value: Self.sortBy),
                URLQueryItem(name: "per_page", value: "\(Self.perPage)")
            ]
        ))
    }
}
