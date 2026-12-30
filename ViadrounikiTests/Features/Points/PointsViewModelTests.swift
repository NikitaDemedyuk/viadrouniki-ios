import Foundation
import Testing
@testable import Viadrouniki

@MainActor
struct PointsViewModelTests {
    @Test func loadFirstPageLoadsPoints() async {
        let viewModel = PointsViewModel(service: MockPointsService())

        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.points.items.count == 3)
        #expect(content.points.hasMore)
    }

    @Test func loadFirstPageWithNoPointsIsLoadedAndEmpty() async {
        let viewModel = PointsViewModel(service: MockPointsService(behavior: .empty))
        viewModel.search = "abc"

        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.points.items.isEmpty)
        #expect(!content.points.hasMore)
        #expect(content.query == "abc")
    }

    @Test func loadFirstPageFailureSetsFailedState() async {
        let serverError = APIError.server(
            status: 500,
            code: nil,
            message: "Boom"
        )

        let viewModel = PointsViewModel(service: MockPointsService(behavior: .failure(serverError)))

        await viewModel.loadFirstPage()

        guard case let .failed(error) = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }
        #expect(error.message == "Boom")
        #expect(error.statusCode == 500)
    }

    @Test func searchChangedWithSameTextRequestsOnce() async {
        let service = ControlledPointsService()
        let viewModel = PointsViewModel(service: service, delay: .zero)
        viewModel.search = "мир"
        await viewModel.searchChanged()

        await viewModel.searchChanged()

        #expect(service.requestedSearches == ["мир"])
    }

    @Test func loadFirstPageIgnoresStaleResponse() async {
        let service = ControlledPointsService()
        service.holdsFirstPage = true
        let viewModel = PointsViewModel(service: service, delay: .zero)

        let first = Task { await viewModel.loadFirstPage() }
        await Task.yield()
        #expect(service.requestedSearches == [""])

        viewModel.search = "мир"
        await viewModel.searchChanged()
        service.releaseFirstPage()
        await first.value

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.points.items.count == 3)

        await viewModel.searchChanged()
        #expect(service.requestedSearches == ["", "мир"])
    }

    @Test func loadMoreAppendsNextPage() async throws {
        let service = ControlledPointsService()
        let viewModel = PointsViewModel(service: service, delay: .zero)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        let lastPoint = try #require(content.points.items.last)
        await viewModel.loadMore(after: lastPoint)

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        #expect(updatedContent.points.items.count == 6)
        #expect(service.requestedPages == [1, 2])
    }

    @Test func loadMoreIgnoresStaleNextPage() async throws {
        let service = ControlledPointsService()
        let viewModel = PointsViewModel(service: service, delay: .zero)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        let lastPoint = try #require(content.points.items.last)
        service.holdsNextPage = true

        let first = Task { await viewModel.loadMore(after: lastPoint) }
        await Task.yield()
        #expect(service.requestedPages == [1, 2])

        viewModel.search = "world"
        await viewModel.searchChanged()
        service.releaseNextPage()
        await first.value

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(updatedContent.points.items.count == 3)
        #expect(updatedContent.query == "world")
    }

    @Test func loadMoreFailureKeepsPoints() async throws {
        let service = ControlledPointsService()
        let viewModel = PointsViewModel(service: service, delay: .zero)
        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        let lastPoint = try #require(content.points.items.last)
        service.failsNextPage = true
        await viewModel.loadMore(after: lastPoint)

        guard case let .loaded(updatedContent) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }

        guard case let .failed(loadError) = updatedContent.loadMoreState else {
            Issue.record("Expected .failed")
            return
        }
        #expect(updatedContent.points.items.count == 3)
        #expect(loadError.message == "Boom")
        #expect(loadError.statusCode == 500)
    }
}
