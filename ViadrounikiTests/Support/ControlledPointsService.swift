import Foundation
@testable import Viadrouniki

final class ControlledPointsService: PointsService {
    private(set) var requestedSearches: [String] = []
    private(set) var requestedPages: [Int] = []
    var holdsFirstPage = false
    var holdsNextPage = false
    var failsNextPage = false
    private var heldContinuation: CheckedContinuation<Void, Never>?

    func fetchPoints(page: Int, search: String) async throws -> Paginated<Point> {
        requestedSearches.append(search)
        requestedPages.append(page)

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

        if page > 1, holdsNextPage {
            holdsNextPage = false
            await withCheckedContinuation { continuation in
                heldContinuation = continuation
            }
        }

        if page > 1, failsNextPage {
            throw APIError.server(status: 500, code: nil, message: "Boom")
        }

        if page == 2 {
            let data = try loadFixture("points-list-page-2")
            return try JSONDecoder.api.decode(Paginated<Point>.self, from: data)
        }

        return try await MockPointsService().fetchPoints(page: page, search: search)
    }

    func releaseFirstPage() {
        heldContinuation?.resume()
        heldContinuation = nil
    }

    func releaseNextPage() {
        heldContinuation?.resume()
        heldContinuation = nil
    }
}
