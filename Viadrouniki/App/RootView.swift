import SwiftUI

struct RootView: View {
    let dependencies: AppDependencies
    @AppStorage(AppTheme.storageKey) private var appTheme = AppTheme.system

    var body: some View {
        TabView {
            Tab("Trips", systemImage: "map") {
                TripsView(
                    tripsService: dependencies.tripsService,
                    tripsStorage: dependencies.tripsStorage
                )
            }
            Tab("Points", systemImage: "mappin.and.ellipse") {
                PointsView(pointsService: dependencies.pointsService)
            }
            Tab("Cars", systemImage: "car") {
                CarsView()
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                ProfileView()
            }
        }
        .preferredColorScheme(appTheme.colorScheme)
    }
}

#Preview {
    RootView(dependencies: AppDependencies(
        tripsService: MockTripsService(),
        tripsStorage: nil,
        pointsService: MockPointsService()
    ))
}
