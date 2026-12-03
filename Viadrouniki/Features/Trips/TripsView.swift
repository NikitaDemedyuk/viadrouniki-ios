import SwiftUI

struct TripsView: View {
    let tripsService: any TripsService

    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Trips",
                systemImage: "map"
            )
            .navigationTitle("Trips")
        }
    }
}

#Preview {
    TripsView(tripsService: MockTripsService())
}
