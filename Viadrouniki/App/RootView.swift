import SwiftUI

struct RootView: View {
    let dependencies: AppDependencies

    var body: some View {
        TabView {
            Tab("Trips", systemImage: "map") {
                TripsView(
                    tripsService: dependencies.tripsService,
                    tripsStorage: dependencies.tripsStorage
                )
            }
            Tab("Points", systemImage: "mappin.and.ellipse") {
                PointsView()
            }
            Tab("Cars", systemImage: "car") {
                CarsView()
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                ProfileView()
            }
        }
    }
}

#Preview {
    RootView(dependencies: AppDependencies(tripsService: MockTripsService(), tripsStorage: nil))
}
