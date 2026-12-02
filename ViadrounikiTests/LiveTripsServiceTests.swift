import Foundation
import Testing
@testable import Viadrouniki

extension StubbedNetworkTests {
    struct LiveTripsServiceTests {
        let baseURL = URL(string: "https://api.viadrouniki.by/v1")!

        private func makeClient() -> HTTPClient {
            let configuration = URLSessionConfiguration.ephemeral
            configuration.protocolClasses = [StubURLProtocol.self]
            return HTTPClient(baseURL: baseURL, session: URLSession(configuration: configuration))
        }

        private func makeService() -> LiveTripsService {
            LiveTripsService(httpClient: makeClient())
        }

        @Test func fetchTripsSendsExpectedRequest() async throws {
            StubURLProtocol.lastRequest = nil
            StubURLProtocol.stub = try .init(
                statusCode: 200,
                headers: ["Content-Type": "application/json"],
                data: loadFixture("trips-list")
            )

            _ = try await makeService().fetchTrips(page: 3, sortOrder: .desc)

            let url = try #require(StubURLProtocol.lastRequest?.url)
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
            // 2. #expect: components?.path равен "/v1/trips"
            #expect(components?.path == "/v1/trips")
            // 3. из components?.queryItems собери словарь [имя: значение]
            let items = components?.queryItems ?? []
            let parameters = Dictionary(uniqueKeysWithValues: items
                .map { ($0.name, $0.value ?? "") })
            #expect(parameters == [
                "page": "3",
                "sort_order": "desc",
                "sort_by": "start_date",
                "per_page": "18",
                "locale": "ru"
            ])
        }
    }
}
