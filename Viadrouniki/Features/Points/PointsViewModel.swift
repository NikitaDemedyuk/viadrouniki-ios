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
    var query: String
}

@Observable
final class PointsViewModel {
    private(set) var state: LoadState<PointsContent> = .idle
    private let service: any PointsService
    private let delay: Duration
    private let prefetchDistance = 3
    var search = ""
    @ObservationIgnored private var loadedSearch: String?
    @ObservationIgnored private var latestRequestID = 0

    init(service: any PointsService, delay: Duration = .milliseconds(300)) {
        self.service = service
        self.delay = delay
    }

    func loadFirstPage() async {
        loadedSearch = nil
        state = .loading

        latestRequestID += 1
        let requestID = latestRequestID
        let query = search

        do {
            let paginated = try await service.fetchPoints(page: 1, search: query)
            guard requestID == latestRequestID else {
                return
            }

            var list = PagedList<Point>()
            list.append(paginated)
            guard requestID == latestRequestID else {
                return
            }

            loadedSearch = query
            state = .loaded(PointsContent(points: list, loadMoreState: .idle, query: query))
        } catch is CancellationError {
            guard requestID == latestRequestID else {
                return
            }

            state = .idle
        } catch {
            guard requestID == latestRequestID else {
                return
            }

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

    func loadMore(after point: Point) async {
        guard case let .loaded(content) = state else {
            return
        }

        if case .loading = content.loadMoreState {
            return
        }

        guard content.points.hasMore else {
            return
        }

        let lastPoints = content.points.items.suffix(prefetchDistance)
        guard lastPoints.contains(where: { $0.id == point.id }) else {
            return
        }

        guard let currentPage = content.points.meta?.currentPage else {
            return
        }

        let nextPage = currentPage + 1
        var updatedContent = content
        updatedContent.loadMoreState = .loading
        state = .loaded(updatedContent)

        var points = content.points
        let query = content.query
        let requestID = latestRequestID

        do {
            let paginated = try await service.fetchPoints(page: nextPage, search: query)

            points.append(paginated)
            guard requestID == latestRequestID else {
                return
            }

            state = .loaded(PointsContent(points: points, loadMoreState: .idle, query: query))
        } catch is CancellationError {
            guard requestID == latestRequestID else {
                return
            }

            updatedContent.loadMoreState = .idle
            state = .loaded(updatedContent)
        } catch {
            guard requestID == latestRequestID else {
                return
            }

            updatedContent.loadMoreState = .failed(LoadError(error))
            state = .loaded(updatedContent)
        }
    }
}
