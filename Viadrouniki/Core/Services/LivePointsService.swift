import Foundation

nonisolated struct LivePointsService: PointsService {
    let httpClient: HTTPClient

    private static let locale = "ru"
    private static let perPage = 20
    private static let isActive = "active"

    func fetchPoints(page: Int, search: String) async throws -> Paginated<Point> {
        try await httpClient.get(Endpoint(
            path: "attractions",
            queryParameters: [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "search", value: search),
                URLQueryItem(name: "locale", value: Self.locale),
                URLQueryItem(name: "is_active", value: Self.isActive),
                URLQueryItem(name: "per_page", value: "\(Self.perPage)")
            ]
        ))
    }
}
