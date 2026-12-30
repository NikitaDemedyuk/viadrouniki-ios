import Foundation

nonisolated struct AppDependencies {
    let tripsService: any TripsService
    let tripsStorage: (any TripsStorage)?
    let pointsService: any PointsService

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

        let livePointsService = LivePointsService(httpClient: httpClient)

        return AppDependencies(
            tripsService: liveTripsService,
            tripsStorage: coreDataTripsStorage,
            pointsService: livePointsService
        )
    }
}
