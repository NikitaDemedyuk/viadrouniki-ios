import Foundation
import Observation

enum LoadMoreTripsState {
    case idle
    case loading
    case failed(LoadError)
}

struct TripsContent {
    var trips: PagedList<Trip>
    var loadMoreState: LoadMoreTripsState
    var refreshError: LoadError?
}

@Observable
final class TripsViewModel {
    private(set) var state: LoadState<TripsContent> = .idle
    private(set) var reconnectCount: Int = 0
    private let service: any TripsService
    private let storage: (any TripsStorage)?
    private let prefetchDistance = 3
    var sortOrder = TripSortOrder.desc
    @ObservationIgnored private var loadedSortOrder = TripSortOrder.desc
    @ObservationIgnored private var isRefreshing = false
    @ObservationIgnored private var latestRequestID = 0

    init(service: any TripsService, storage: (any TripsStorage)? = nil) {
        self.service = service
        self.storage = storage
    }

    var canSort: Bool {
        if case let .loaded(content) = state {
            return content.trips.meta != nil
        }
        return false
    }

    func loadFirstPage() async {
        state = .loading

        latestRequestID += 1
        let requestID = latestRequestID

        do {
            let storedTrips = try? await storage?.loadTrips()

            if let storedTrips, !storedTrips.isEmpty {
                guard requestID == latestRequestID else {
                    return
                }

                state = .loaded(TripsContent(
                    trips: PagedList(items: storedTrips),
                    loadMoreState: .idle
                ))
            }

            let paginated = try await service.fetchTrips(page: 1, sortOrder: sortOrder)
            var list = PagedList<Trip>()
            list.append(paginated)
            guard requestID == latestRequestID else {
                return
            }
            state = .loaded(TripsContent(trips: list, loadMoreState: .idle))
            if sortOrder == .desc {
                try? await storage?.replaceTrips(with: list.items)
            }
        } catch is CancellationError {
            guard requestID == latestRequestID else {
                return
            }
            state = .idle
        } catch {
            guard requestID == latestRequestID else {
                return
            }
            if case var .loaded(content) = state {
                content.refreshError = LoadError(error)
                state = .loaded(content)
            } else {
                state = .failed(LoadError(error))
            }
        }
    }

    func loadMore(after trip: Trip) async {
        guard case let .loaded(content) = state else {
            return
        }

        if case .loading = content.loadMoreState {
            return
        }
        guard content.trips.hasMore else {
            return
        }
        let lastTrips = content.trips.items.suffix(prefetchDistance)
        guard lastTrips.contains(where: { $0.id == trip.id }) else {
            return
        }

        guard let currentPage = content.trips.meta?.currentPage else {
            return
        }

        let nextPage = currentPage + 1
        var updatedContent = content
        updatedContent.loadMoreState = .loading
        state = .loaded(updatedContent)

        var trips = content.trips
        let order = loadedSortOrder

        do {
            let paginated = try await service.fetchTrips(page: nextPage, sortOrder: order)
            guard canApplyNextPage(to: content.trips, order: order) else {
                return
            }

            trips.append(paginated)
            state = .loaded(TripsContent(trips: trips, loadMoreState: .idle))
        } catch is CancellationError {
            guard canApplyNextPage(to: content.trips, order: order) else {
                return
            }

            updatedContent.loadMoreState = .idle
            state = .loaded(updatedContent)
        } catch {
            guard canApplyNextPage(to: content.trips, order: order) else {
                return
            }

            updatedContent.loadMoreState = .failed(LoadError(error))
            state = .loaded(updatedContent)
        }
    }

    private func canApplyNextPage(to trips: PagedList<Trip>, order: TripSortOrder) -> Bool {
        guard order == loadedSortOrder, case let .loaded(current) = state else {
            return false
        }
        return current.trips == trips
    }

    func refresh() async {
        guard !isRefreshing else {
            return
        }
        isRefreshing = true
        defer { isRefreshing = false }

        guard case let .loaded(content) = state else {
            await loadFirstPage()
            return
        }

        let order = loadedSortOrder

        do {
            let paginated = try await service.fetchTrips(page: 1, sortOrder: order)
            guard order == loadedSortOrder else {
                return
            }
            var trips = PagedList<Trip>()
            trips.append(paginated)
            if content.refreshError != nil {
                reconnectCount += 1
            }
            state = .loaded(TripsContent(trips: trips, loadMoreState: .idle))
            if order == .desc {
                try? await storage?.replaceTrips(with: paginated.data)
            }
        } catch is CancellationError {
            return
        } catch {
            guard order == loadedSortOrder else {
                return
            }
            if case var .loaded(content) = state {
                content.refreshError = LoadError(error)
                state = .loaded(content)
            }
        }
    }

    func loadAfterSortOrderChanged() async {
        latestRequestID += 1
        let requestID = latestRequestID

        guard sortOrder != loadedSortOrder else {
            return
        }

        let order = sortOrder

        do {
            let paginated = try await service.fetchTrips(page: 1, sortOrder: sortOrder)
            var list = PagedList<Trip>()
            list.append(paginated)
            guard requestID == latestRequestID else {
                return
            }
            state = .loaded(TripsContent(trips: list, loadMoreState: .idle))
            loadedSortOrder = order
            if sortOrder == .desc {
                try? await storage?.replaceTrips(with: list.items)
            }
        } catch is CancellationError {
            guard requestID == latestRequestID else {
                return
            }
            sortOrder = loadedSortOrder
        } catch {
            guard requestID == latestRequestID else {
                return
            }
            sortOrder = loadedSortOrder
            if case var .loaded(content) = state {
                content.refreshError = LoadError(error)
                state = .loaded(content)
            }
        }
    }
}
