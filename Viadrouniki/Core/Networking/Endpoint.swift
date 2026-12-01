import Foundation

nonisolated struct Endpoint: Sendable {
    let path: String
    var queryParameters: [URLQueryItem] = []

    func url(baseURL: URL) -> URL? {
        let fullURL = baseURL.appending(path: path)

        guard var components = URLComponents(url: fullURL, resolvingAgainstBaseURL: false) else {
            return nil
        }

        if !queryParameters.isEmpty {
            components.queryItems = queryParameters
        }

        return components.url
    }
}
