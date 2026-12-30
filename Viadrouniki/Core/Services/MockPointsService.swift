import Foundation

nonisolated struct MockPointsService: PointsService {
    enum Behavior {
        case success
        case failure(APIError)
        case loading
        case empty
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
        case .empty:
            break
        }
    }

    func fetchPoints(page _: Int, search _: String) async throws -> Paginated<Point> {
        try await applyBehavior()

        if case .empty = behavior {
            return try load("points-empty")
        } else {
            return try load("points-list")
        }
    }
}
