import Foundation
import Testing
@testable import Viadrouniki

@MainActor
struct TripsViewModelTests {
    private let serverError = APIError.server(
        status: 500,
        code: nil,
        message: "Boom"
    )

    private func makeTripsPage(fixture name: String) throws -> Paginated<Trip> {
        let data = try loadFixture(name)
        return try JSONDecoder.api.decode(Paginated<Trip>.self, from: data)
    }

    @Test func loadFirstPageLoadsTrips() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let service = ControlledTripsService(tripsResult: .success(trips))
        let viewModel = TripsViewModel(service: service)

        await viewModel.loadFirstPage()
        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items.count == trips.data.count)
    }

    @Test func loadFirstPageWithNoTripsIsLoadedAndEmpty() async {
        let emptyPage = Paginated<Trip>(
            data: [],
            meta: PageMeta(currentPage: 1, lastPage: 1, total: 0)
        )

        let service = ControlledTripsService(tripsResult: .success(emptyPage))
        let viewModel = TripsViewModel(service: service)

        await viewModel.loadFirstPage()
        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items.isEmpty)
        #expect(!content.trips.hasMore)
    }

    @Test func loadFirstPageFailureSetsFailedState() async {
        let service = ControlledTripsService(tripsResult: .failure(serverError))
        let viewModel = TripsViewModel(service: service)

        await viewModel.loadFirstPage()
        guard case let .failed(error) = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }
        #expect(error.message == "Boom")
        #expect(error.statusCode == 500)
    }

    @Test func loadMoreAppendsNextPage() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let page2 = try makeTripsPage(fixture: "trips-list-page-2")

        let service = ControlledTripsService(tripsResult: .success(page1))
        service.resultsByPage[2] = .success(page2)
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        let lastTrip = try #require(content.trips.items.last)
        await viewModel.loadMore(after: lastTrip)

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(page1.data.count + page2.data.count == updatedContent.trips.items.count)
        #expect(service.requestedPages == [1, 2])

        if case .idle = updatedContent.loadMoreState {
        } else {
            Issue.record("Expected .idle")
        }
    }

    @Test func loadMoreFailureKeepsTripsAndSetsLoadMoreFailed() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        service.resultsByPage[2] = .failure(serverError)
        let viewModel = TripsViewModel(service: service)

        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        let lastTrip = try #require(content.trips.items.last)
        await viewModel.loadMore(after: lastTrip)

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(page1.data.count == updatedContent.trips.items.count)

        guard case let .failed(loadError) = updatedContent.loadMoreState else {
            Issue.record("Expected .failed")
            return
        }
        #expect(loadError.message == "Boom")
        #expect(loadError.statusCode == 500)
    }

    @Test func refreshReplacesTripsWithFirstPage() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let page2 = try makeTripsPage(fixture: "trips-list-page-2")

        let service = ControlledTripsService(tripsResult: .success(page1))
        service.resultsByPage[2] = .success(page2)
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        let lastTrip = try #require(content.trips.items.last)
        await viewModel.loadMore(after: lastTrip)

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(page1.data.count + page2.data.count == updatedContent.trips.items.count)

        await viewModel.refresh()
        guard case let .loaded(refreshedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(page1.data.count == refreshedContent.trips.items.count)
        #expect(service.requestedPages == [1, 2, 1])

        if case .idle = refreshedContent.loadMoreState {
        } else {
            Issue.record("Expected .idle")
        }
    }

    @Test func refreshFailureKeepsCurrentState() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        service.resultsByPage[1] = .failure(serverError)
        await viewModel.refresh()

        guard case let .loaded(refreshedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items.count == refreshedContent.trips.items.count)
        #expect(service.requestedPages == [1, 1])

        if case .idle = refreshedContent.loadMoreState {
        } else {
            Issue.record("Expected .idle")
        }
    }

    @Test func refreshFromFailedStateLoadsFirstPage() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .failure(serverError))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }

        service.resultsByPage[1] = .success(page1)

        await viewModel.refresh()
        guard case let .loaded(refreshedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(page1.data.count == refreshedContent.trips.items.count)
        #expect(service.requestedPages == [1, 1])
    }

    @Test func refreshWhileRefreshingIsIgnored() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()
        service.holdsFirstPage = true
        let firstRefresh = Task { await viewModel.refresh() }
        await Task.yield()
        #expect(service.requestedPages == [1, 1])

        await viewModel.refresh()
        #expect(service.requestedPages == [1, 1])

        service.releaseFirstPage()
        await firstRefresh.value

        guard case let .loaded(refreshedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(page1.data.count == refreshedContent.trips.items.count)

        if case .idle = refreshedContent.loadMoreState {
        } else {
            Issue.record("Expected .idle")
        }
    }

    @Test func loadFirstPageCancellationDoesNotFail() async {
        let service = ControlledTripsService(tripsResult: .failure(CancellationError()))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        if case .idle = viewModel.state {
        } else {
            Issue.record("Expected .idle")
        }
    }

    @Test func loadMoreCancellationKeepsListAndAllowsRetry() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        service.resultsByPage[2] = .failure(CancellationError())

        let lastTrip = try #require(content.trips.items.last)
        await viewModel.loadMore(after: lastTrip)

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(updatedContent.trips.items.count == page1.data.count)

        if case .idle = updatedContent.loadMoreState {} else {
            Issue.record("Expected .idle")
        }
    }

    @Test func refreshDuringInitialLoadKeepsFreshResult() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let emptyPage = Paginated<Trip>(
            data: [],
            meta: PageMeta(currentPage: 1, lastPage: 1, total: 0)
        )

        let service = ControlledTripsService(tripsResult: .success(emptyPage))
        service.holdsFirstPage = true
        let viewModel = TripsViewModel(service: service)

        let first = Task { await viewModel.loadFirstPage() }
        await Task.yield()
        #expect(service.requestedPages == [1])

        service.resultsByPage[1] = .success(page1)
        await viewModel.refresh()

        service.releaseFirstPage()
        await first.value

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items.count == page1.data.count)
    }

    @Test func refreshFailureSetsRefreshError() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        service.resultsByPage[1] = .failure(serverError)
        await viewModel.refresh()

        guard case let .loaded(refreshedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(refreshedContent.trips.items.count == content.trips.items.count)
        #expect(refreshedContent.refreshError != nil)
        #expect(refreshedContent.refreshError?.message == "Boom")
    }

    @Test func refreshCancellationDoesNotSetRefreshError() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        service.resultsByPage[1] = .failure(CancellationError())
        await viewModel.refresh()

        guard case let .loaded(refreshedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(refreshedContent.trips.items.count == content.trips.items.count)
        #expect(refreshedContent.refreshError == nil)
    }

    @Test func loadFirstPageShowsStoredTripsWhileLoading() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let storedTrip = try #require(page1.data.first)

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        try await storage.replaceTrips(with: [storedTrip])
        let viewModel = TripsViewModel(service: service, storage: storage)

        service.holdsFirstPage = true
        let loading = Task { await viewModel.loadFirstPage() }
        await Task.yield()
        #expect(service.requestedPages == [1])
        let stateWhileLoading = viewModel.state

        service.releaseFirstPage()
        await loading.value

        guard case let .loaded(storedContent) = stateWhileLoading else {
            Issue.record("Expected .loaded while loading")
            return
        }
        #expect(storedContent.trips.items == [storedTrip])

        guard case let .loaded(freshContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(freshContent.trips.items == page1.data)
    }

    @Test func loadFirstPageSavesFreshTrips() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)

        await viewModel.loadFirstPage()
        let storedTrips = try await storage.loadTrips()
        #expect(storedTrips == page1.data)
    }

    @Test func refreshUpdatesTripsInStorage() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)
        await viewModel.loadFirstPage()

        let emptyPage = Paginated<Trip>(
            data: [],
            meta: PageMeta(currentPage: 1, lastPage: 1, total: 0)
        )
        service.resultsByPage[1] = .success(emptyPage)
        await viewModel.refresh()

        let storedTrips = try await storage.loadTrips()
        #expect(storedTrips == emptyPage.data)
    }

    @Test func loadMoreDoesNotUpdateStorage() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let page2 = try makeTripsPage(fixture: "trips-list-page-2")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        service.resultsByPage[2] = .success(page2)
        let viewModel = TripsViewModel(service: service, storage: storage)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(storage.trips == page1.data)

        let lastTrip = try #require(content.trips.items.last)
        await viewModel.loadMore(after: lastTrip)
        #expect(storage.trips == page1.data)
        #expect(service.requestedPages == [1, 2])
    }

    @Test func loadMoreIgnoresStaleNextPageAfterRefresh() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let page2 = try makeTripsPage(fixture: "trips-list-page-2")
        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()
        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        let lastTrip = try #require(content.trips.items.last)
        service.resultsByPage[2] = .success(page2)
        service.holdsNextPage = true

        let first = Task { await viewModel.loadMore(after: lastTrip) }
        await Task.yield()
        #expect(service.requestedPages == [1, 2])
        service.resultsByPage[1] = .success(page2)
        await viewModel.refresh()
        service.releaseFirstPage()
        await first.value

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(updatedContent.trips.items == page2.data)
    }

    @Test func loadFirstPageFailureKeepsStoredTrips() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .failure(serverError))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)
        try await storage.replaceTrips(with: page1.data)

        await viewModel.loadFirstPage()
        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items == page1.data)
        #expect(content.refreshError != nil)
    }

    @Test func loadFirstPageShowsFreshTripsWhenStorageFails() async throws {
        let trips = try makeTripsPage(fixture: "trips-list")
        let service = ControlledTripsService(tripsResult: .success(trips))
        let storage = InMemoryTripsStorage()
        storage.error = APIError.server(status: 500, code: nil, message: "Disk")
        let viewModel = TripsViewModel(service: service, storage: storage)

        await viewModel.loadFirstPage()
        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items.count == trips.data.count)
        #expect(storage.trips.isEmpty)
    }

    @Test func loadFirstPageShowsErrorWhenStorageAndNetworkFail() async {
        let service = ControlledTripsService(tripsResult: .failure(serverError))
        let storage = InMemoryTripsStorage()
        storage.error = APIError.server(status: 500, code: nil, message: "Disk")
        let viewModel = TripsViewModel(service: service, storage: storage)

        await viewModel.loadFirstPage()
        guard case let .failed(error) = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }
        #expect(error.message == "Boom")
        #expect(error.statusCode == 500)
        #expect(storage.trips.isEmpty)
    }

    @Test func refreshAfterFailureIncrementsReconnectCount() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        service.tripsResult = .failure(serverError)
        await viewModel.refresh()

        guard case let .loaded(refreshedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(refreshedContent.trips.items.count == content.trips.items.count)
        #expect(refreshedContent.refreshError != nil)
        #expect(refreshedContent.refreshError?.message == "Boom")

        service.tripsResult = .success(page1)
        await viewModel.refresh()
        #expect(viewModel.reconnectCount == 1)
    }

    @Test func loadsTripsAfterSortOrderChanged() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let page2 = try makeTripsPage(fixture: "trips-list-page-2")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)
        await viewModel.loadFirstPage()

        service.resultsByPage[1] = .success(page2)
        viewModel.sortOrder = .asc
        await viewModel.loadAfterSortOrderChanged()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        let storedTrips = try await storage.loadTrips()
        #expect(storedTrips == page1.data)
        #expect(content.trips.items == page2.data)
        #expect(service.requestedSortOrders == [.desc, .asc])
    }

    @Test func sortOrderFailureKeepsTripsAndRestoresOrder() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)
        await viewModel.loadFirstPage()

        service.resultsByPage[1] = .failure(serverError)
        viewModel.sortOrder = .asc
        await viewModel.loadAfterSortOrderChanged()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        let storedTrips = try await storage.loadTrips()
        #expect(storedTrips == page1.data)
        #expect(content.trips.items == page1.data)
        #expect(service.requestedSortOrders == [.desc, .asc])
        #expect(content.refreshError != nil)
        #expect(content.refreshError?.message == "Boom")
        #expect(viewModel.sortOrder == .desc)
    }

    @Test func sortOrderRollbackDoesNotReload() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)
        await viewModel.loadFirstPage()

        service.resultsByPage[1] = .failure(serverError)
        viewModel.sortOrder = .asc
        await viewModel.loadAfterSortOrderChanged()

        service.resultsByPage[1] = .success(page1)
        await viewModel.loadAfterSortOrderChanged()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(service.requestedSortOrders == [.desc, .asc])
        #expect(content.refreshError != nil)
    }

    @Test func sortOrderStaleFailureIsIgnored() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)

        await viewModel.loadFirstPage()
        service.holdsFirstPage = true
        service.resultsByPage[1] = .failure(serverError)

        viewModel.sortOrder = .asc
        let first = Task {
            await viewModel.loadAfterSortOrderChanged()
        }
        await Task.yield()
        #expect(service.requestedSortOrders == [.desc, .asc])

        viewModel.sortOrder = .desc
        await viewModel.loadAfterSortOrderChanged()
        service.releaseFirstPage()
        await first.value

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items == page1.data)
        #expect(viewModel.sortOrder == .desc)
        #expect(content.refreshError == nil)
    }

    @Test func sortOrderCancellationDoesNotShowError() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)
        await viewModel.loadFirstPage()

        service.resultsByPage[1] = .failure(CancellationError())
        viewModel.sortOrder = .asc
        await viewModel.loadAfterSortOrderChanged()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(content.trips.items == page1.data)
        #expect(viewModel.sortOrder == .desc)
        #expect(content.refreshError == nil)
    }

    @Test func refreshInOldestOrderDoesNotReplaceStoredTrips() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let storage = InMemoryTripsStorage()
        let viewModel = TripsViewModel(service: service, storage: storage)
        await viewModel.loadFirstPage()

        viewModel.sortOrder = .asc
        await viewModel.loadAfterSortOrderChanged()

        let emptyPage = Paginated<Trip>(
            data: [],
            meta: PageMeta(currentPage: 1, lastPage: 1, total: 0)
        )
        service.resultsByPage[1] = .success(emptyPage)
        await viewModel.refresh()

        let storedTrips = try await storage.loadTrips()
        #expect(storedTrips == page1.data)
    }

    @Test func staleRefreshDoesNotReplaceSortedTrips() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let page2 = try makeTripsPage(fixture: "trips-list-page-2")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)

        await viewModel.loadFirstPage()
        service.holdsFirstPage = true

        let first = Task {
            await viewModel.refresh()
        }
        await Task.yield()
        #expect(service.requestedPages == [1, 1])

        service.resultsByPage[1] = .success(page2)
        viewModel.sortOrder = .asc
        await viewModel.loadAfterSortOrderChanged()
        service.releaseFirstPage()
        await first.value

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items == page2.data)
        #expect(viewModel.sortOrder == .asc)
    }

    @Test func staleLoadMoreDoesNotReplaceSortedTrips() async throws {
        let page1 = try makeTripsPage(fixture: "trips-list")
        let page2 = try makeTripsPage(fixture: "trips-list-page-2")

        let service = ControlledTripsService(tripsResult: .success(page1))
        let viewModel = TripsViewModel(service: service)

        await viewModel.loadFirstPage()
        service.resultsByPage[2] = .success(page2)
        service.holdsNextPage = true
        let lastTrip = try #require(page1.data.last)
        let first = Task {
            await viewModel.loadMore(after: lastTrip)
        }
        await Task.yield()
        #expect(service.requestedPages == [1, 2])

        viewModel.sortOrder = .asc
        await viewModel.loadAfterSortOrderChanged()
        service.releaseFirstPage()
        await first.value

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.trips.items == page1.data)
    }
}
