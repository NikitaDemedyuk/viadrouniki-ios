@testable import Viadrouniki

final class ControlledPointsService: PointsService {
    private(set) var requestedSearches: [String] = []
    var holdsFirstPage = false
    private var heldContinuation: CheckedContinuation<Void, Never>?

    func fetchPoints(page: Int, search: String) async throws -> Paginated<Point> {
        requestedSearches.append(search)

        if holdsFirstPage {
            holdsFirstPage = false
            await withCheckedContinuation { continuation in
                heldContinuation = continuation
            }

            return try await MockPointsService(behavior: .empty).fetchPoints(
                page: page,
                search: search
            )
        }

        return try await MockPointsService().fetchPoints(page: page, search: search)
    }

    func releaseFirstPage() {
        heldContinuation?.resume()
        heldContinuation = nil
    }
}
