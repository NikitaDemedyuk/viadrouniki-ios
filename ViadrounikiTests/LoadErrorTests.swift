import Foundation
import Testing
@testable import Viadrouniki

struct LoadErrorTests {
    @Test func serverErrorWithMessage() {
        let loadError = LoadError(APIError.server(status: 500, code: nil, message: "Boom"))
        #expect(loadError.message == "Boom")
        #expect(loadError.statusCode == 500)
    }

    @Test func serverErrorWithoutMessage() {
        let loadError = LoadError(APIError.server(status: 500, code: nil, message: nil))
        #expect(loadError.message == LoadError.somethingWentWrong)
        #expect(loadError.statusCode == 500)
    }

    @Test func unauthorizedError() {
        let loadError = LoadError(APIError.unauthorized)
        #expect(loadError.statusCode == 401)
        #expect(!loadError.message.isEmpty)
    }

    @Test func transportError() {
        let loadError = LoadError(APIError.transport(URLError(.notConnectedToInternet)))
        #expect(loadError.statusCode == nil)
        #expect(!loadError.message.isEmpty)
    }

    @Test func decodingError() {
        let loadError = LoadError(APIError.decoding(URLError(.badServerResponse)))
        #expect(loadError.statusCode == nil)
        #expect(loadError.message == LoadError.somethingWentWrong)
    }

    @Test func invalidURLError() {
        let loadError = LoadError(APIError.invalidURL)
        #expect(loadError.statusCode == nil)
        #expect(loadError.message == LoadError.somethingWentWrong)
    }

    @Test func invalidResponseError() {
        let loadError = LoadError(APIError.invalidResponse)
        #expect(loadError.statusCode == nil)
        #expect(loadError.message == LoadError.somethingWentWrong)
    }

    @Test func nonAPIError() {
        let loadError = LoadError(URLError(.timedOut))
        #expect(loadError.statusCode == nil)
        #expect(loadError.message == LoadError.somethingWentWrong)
    }
}
