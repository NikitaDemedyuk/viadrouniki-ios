import Foundation

nonisolated struct AppDependencies {
    let tripsService: any TripsService
    let tripsStorage: (any TripsStorage)?

    static func live() -> AppDependencies {
        guard let url = URL(string: "https://api.viadrouniki.by/v1") else {
            fatalError("Error")
        }

        let httpClient = HTTPClient(
            baseURL: url,
            session: URLSession(configuration: .default)
        )

        let liveTripsService = LiveTripsService(httpClient: httpClient)
        let coreDataTripsStorage = CoreDataTripsStorage()
        return AppDependencies(tripsService: liveTripsService, tripsStorage: coreDataTripsStorage)
    }
}
