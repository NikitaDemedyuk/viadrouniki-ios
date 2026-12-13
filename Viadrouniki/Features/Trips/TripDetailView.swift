import SwiftUI

struct TripDetailView: View {
    @State private var viewModel: TripDetailViewModel

    init(route: TripRoute, service: any TripsService) {
        _viewModel = State(initialValue: TripDetailViewModel(
            slug: route.slug,
            preview: route.preview,
            service: service
        ))
    }

    var body: some View {
        Group {
            if let trip = viewModel.trip {
                Text(trip.title)
            } else {
                ProgressView()
            }
        }.task {
            if case .idle = viewModel.state {
                await viewModel.load()
            }
        }
    }
}

#Preview("Without preview") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: nil),
        service: MockTripsService()
    )
}

#Preview("With preview") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: .preview),
        service: MockTripsService()
    )
}
