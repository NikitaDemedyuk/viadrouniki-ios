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

        await viewModel.loadFirstPage()

        guard case let .loaded(content) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(content.points.items.isEmpty)
        #expect(!content.points.hasMore)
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
}
