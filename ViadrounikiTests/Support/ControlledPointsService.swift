@testable import Viadrouniki

final class ControlledPointsService: PointsService {
    private(set) var requestedSearches: [String] = []

    func fetchPoints(page: Int, search: String) async throws -> Paginated<Point> {
        requestedSearches.append(search)

        return try await MockPointsService().fetchPoints(page: page, search: search)
    }
}
