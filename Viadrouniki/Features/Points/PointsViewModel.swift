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
    private let delay: Duration
    private var loadedSearch: String?
    var search = ""

    init(service: any PointsService, delay: Duration = .milliseconds(300)) {
        self.service = service
        self.delay = delay
    }

    func loadFirstPage() async {
        loadedSearch = nil
        state = .loading
        let query = search

        do {
            let paginated = try await service.fetchPoints(page: 1, search: query)
            var list = PagedList<Point>()
            list.append(paginated)
            loadedSearch = query
            state = .loaded(PointsContent(points: list, loadMoreState: .idle))
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(LoadError(error))
        }
    }

    func searchChanged() async {
        if search == loadedSearch {
            return
        }

        try? await Task.sleep(for: delay)
        if Task.isCancelled {
            return
        }

        await loadFirstPage()
    }
}
