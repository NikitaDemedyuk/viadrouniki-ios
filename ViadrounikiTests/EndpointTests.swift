import Foundation
import Testing
@testable import Viadrouniki

struct EndpointTests {
    let baseURL = URL(string: "https://api.viadrouniki.by/v1")!

    @Test func buildsURLFromPathWithoutSlash() {
        let endpoint = Endpoint(path: "trips")
        let expectedAbsoluteUrl = "https://api.viadrouniki.by/v1/trips"
        #expect(endpoint.url(baseURL: baseURL)?
            .absoluteString == expectedAbsoluteUrl)
    }

    @Test func buildsURLFromPathWithSlash() {
        let endpoint = Endpoint(path: "/trips")
        let expectedAbsoluteUrl = "https://api.viadrouniki.by/v1/trips"
        #expect(endpoint.url(baseURL: baseURL)?
            .absoluteString == expectedAbsoluteUrl)
    }

    @Test func buildsURLFromPathWithQueryItems() {
        let endpoint = Endpoint(
            path: "trips",
            queryParameters: [
                URLQueryItem(name: "page", value: "2"),
                URLQueryItem(name: "per_page", value: "18")
            ]
        )

        let expectedAbsoluteUrl = "https://api.viadrouniki.by/v1/trips?page=2&per_page=18"
        #expect(endpoint.url(baseURL: baseURL)?
            .absoluteString == expectedAbsoluteUrl)
    }

    @Test func buildsURLFromPathWithSearchQueryItem() throws {
        let endpoint = Endpoint(
            path: "trips",
            queryParameters: [
                URLQueryItem(name: "search", value: "Вёдра №1")
            ]
        )

        let expectedAbsoluteUrl = "https://api.viadrouniki.by/v1/trips?search=%D0%92%D1%91%D0%B4%D1%80%D0%B0%20%E2%84%961"
        let absoluteStringUrl = try #require(endpoint.url(baseURL: baseURL)).absoluteString

        #expect(absoluteStringUrl == expectedAbsoluteUrl)
        #expect(!absoluteStringUrl.contains(" "))
    }
}
