import Foundation

nonisolated struct HTTPClient: Sendable {
    let baseURL: URL
    let session: URLSession

    func get<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        guard let url = endpoint.url(baseURL: baseURL) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch let error as URLError {
            throw APIError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if http.statusCode == 401 {
            throw APIError.unauthorized
        }

        guard (200 ..< 300).contains(http.statusCode) else {
            let contentType = http.value(forHTTPHeaderField: "Content-Type") ?? ""
            var body: APIErrorBody?
            if contentType.contains("application/json") {
                body = try? JSONDecoder.api.decode(APIErrorBody.self, from: data)
            }
            throw APIError.server(
                status: http.statusCode,
                code: body?.errorCode,
                message: body?.message
            )
        }

        do {
            return try JSONDecoder.api.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }
}
