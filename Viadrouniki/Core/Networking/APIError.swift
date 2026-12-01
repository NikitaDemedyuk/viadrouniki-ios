import Foundation

nonisolated enum APIError: Error {
    case unauthorized
    case server(status: Int, code: String?, message: String?)
    case decoding(Error)
    case transport(URLError)
    case invalidURL
    case invalidResponse
}

nonisolated struct APIErrorBody: Decodable {
    let message: String
    let errorCode: String?
}
