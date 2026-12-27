import Foundation
import Observation

enum LoadMorePointsState {
    case idle
    case loading
    case failed(LoadError)
}

struct PointsContent {
    var points: PagedList<Point>
    var loadMoreState: LoadMorePointsState
    var refreshError: LoadError?
}

@Observable
final class PointsViewModel {
    private(set) var state: LoadState<PointsContent> = .idle
    private let service: any PointsService
    var search = ""

    init(service: any PointsService) {
        self.service = service
    }

    func loadFirstPage() async {
        state = .loading

        do {
            let paginated = try await service.fetchPoints(page: 1, search: search)
            var list = PagedList<Point>()
            list.append(paginated)
            state = .loaded(PointsContent(points: list, loadMoreState: .idle))
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(LoadError(error))
        }
    }
}
