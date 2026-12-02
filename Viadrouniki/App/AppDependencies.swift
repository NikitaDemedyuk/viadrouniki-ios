import Foundation

nonisolated struct AppDependencies {
    let tripsService: any TripsService

    static func live() -> AppDependencies {
        guard let url = URL(string: "https://api.viadrouniki.by/v1") else {
            fatalError("Error")
        }

        let httpClient = HTTPClient(
            baseURL: url,
            session: URLSession(configuration: .default)
        )

        let liveTripsService = LiveTripsService(httpClient: httpClient)
        return AppDependencies(tripsService: liveTripsService)
    }
}
