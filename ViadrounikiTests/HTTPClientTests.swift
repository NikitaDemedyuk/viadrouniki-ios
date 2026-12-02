import Foundation
import Testing
@testable import Viadrouniki

extension StubbedNetworkTests {
    struct HTTPClientTests {
        let baseURL = URL(string: "https://api.viadrouniki.by/v1")!

        private func makeClient() -> HTTPClient {
            let configuration = URLSessionConfiguration.ephemeral
            configuration.protocolClasses = [StubURLProtocol.self]
            return HTTPClient(baseURL: baseURL, session: URLSession(configuration: configuration))
        }

        @Test func returnsDecodedPageOnSuccess() async throws {
            StubURLProtocol.stub = try .init(
                statusCode: 200,
                headers: ["Content-Type": "application/json"],
                data: loadFixture("trips-list")
            )

            let page: PageEnvelope<Trip> = try await makeClient().get(Endpoint(path: "trips"))

            #expect(page.meta.lastPage == 25)
            #expect(page.data.count == 2)
        }

        @Test func throwsUnauthorizedOn401() async {
            StubURLProtocol.stub = .init(statusCode: 401, headers: [:], data: Data())

            do {
                let _: PageEnvelope<Trip> = try await makeClient().get(Endpoint(path: "trips"))
                Issue.record("Expected an error, but the request succeeded")
            } catch let error as APIError {
                guard case .unauthorized = error else {
                    Issue.record("Expected .unauthorized, got \(error)")
                    return
                }
            } catch {
                Issue.record("Expected APIError, got \(error)")
            }
        }

        @Test func throwsServerErrorWithCodeAndMessageOn500() async {
            StubURLProtocol.stub = .init(
                statusCode: 500,
                headers: ["Content-Type": "application/json"],
                data: Data(#"{"message":"Server error","error_code":"server_error"}"#.utf8)
            )

            do {
                let _: PageEnvelope<Trip> = try await makeClient().get(Endpoint(path: "trips"))
                Issue.record("Expected an error, but the request succeeded")
            } catch let error as APIError {
                guard case let .server(status, code, message) = error else {
                    Issue.record("Expected .server, got \(error)")
                    return
                }

                #expect(status == 500)
                #expect(code == "server_error")
                #expect(message == "Server error")
            } catch {
                Issue.record("Expected APIError, got \(error)")
            }
        }

        @Test func throwsDecodingErrorOnBrokenJSON() async {
            StubURLProtocol.stub = .init(
                statusCode: 200,
                headers: ["Content-Type": "application/json"],
                data: Data("not json".utf8)
            )

            do {
                let _: PageEnvelope<Trip> = try await makeClient().get(Endpoint(path: "trips"))
                Issue.record("Expected an error, but the request succeeded")
            } catch let error as APIError {
                guard case .decoding = error else {
                    Issue.record("Expected .decoding, got \(error)")
                    return
                }
            } catch {
                Issue.record("Expected APIError, got \(error)")
            }
        }

        @Test func throwsCancellationErrorWhenTaskIsCancelled() async {
            StubURLProtocol.stub = .init(
                statusCode: 200,
                headers: [:],
                data: Data(),
                hangs: true
            )

            let client = makeClient()
            let task = Task {
                let _: PageEnvelope<Trip> = try await client.get(Endpoint(path: "trips"))
            }

            task.cancel()

            do {
                try await task.value
                Issue.record("Expected CancellationError, but the request succeeded")
            } catch is CancellationError {
            } catch {
                Issue.record("Expected CancellationError, got \(error)")
            }
        }
    }
}
