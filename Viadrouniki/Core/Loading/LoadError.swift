import Foundation

nonisolated struct LoadError: Equatable, Sendable {
    let message: String
    let statusCode: Int?

    static var somethingWentWrong: String {
        String(localized: "Something went wrong. Please try again.")
    }

    init(_ error: Error) {
        guard let apiError = error as? APIError else {
            message = LoadError.somethingWentWrong
            statusCode = nil

            return
        }

        switch apiError {
        case let .server(status, _, message):
            self.message = message ?? LoadError.somethingWentWrong
            statusCode = status
        case .unauthorized:
            message = String(localized: "Please sign in again.")
            statusCode = 401
        case .transport:
            message = String(localized: "Check your internet connection and try again.")
            statusCode = nil
        case .decoding, .invalidURL, .invalidResponse:
            message = LoadError.somethingWentWrong
            statusCode = nil
        }
    }
}
