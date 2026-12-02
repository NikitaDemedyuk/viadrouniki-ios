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
            #expect(components?.path == "/v1/trips")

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

        @Test func fetchTripSendsExpectedRequest() async throws {
            StubURLProtocol.lastRequest = nil
            StubURLProtocol.stub = try .init(
                statusCode: 200,
                headers: ["Content-Type": "application/json"],
                data: loadFixture("trip-detail")
            )

            _ = try await makeService().fetchTrip(slug: "vedra-73")

            let url = try #require(StubURLProtocol.lastRequest?.url)
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
            #expect(components?.path == "/v1/trips/slug/vedra-73")
            #expect(components?.queryItems == nil)
        }

        @Test func fetchTripExpectedResponse() async throws {
            StubURLProtocol.lastRequest = nil
            StubURLProtocol.stub = try .init(
                statusCode: 200,
                headers: ["Content-Type": "application/json"],
                data: loadFixture("trip-detail")
            )

            let trip = try await makeService().fetchTrip(slug: "vedra-73")
            #expect(trip.slug == "vedra-73")
            #expect(trip.number == 73)
        }
    }
}
