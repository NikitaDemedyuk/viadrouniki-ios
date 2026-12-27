import Foundation

nonisolated protocol PointsService {
    func fetchPoints(page: Int, search: String) async throws -> Paginated<Point>
}
