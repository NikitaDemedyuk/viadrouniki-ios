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
            if let error = viewModel.loadError {
                LoadErrorView(title: "Couldn't load trip", message: error.message, onRetry: {
                    Task {
                        await viewModel.load()
                    }
                })
            } else if let trip = viewModel.trip {
                let data = TripDetailData(trip: trip)
                ScrollView {
                    TripGalleryView(urls: data.galleryURLs)

                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        VStack(alignment: .leading) {
                            HStack {
                                Text(verbatim: trip.title).font(.title).bold()

                                if let statusText = data.statusText {
                                    StatusChip(value: statusText)
                                }
                            }

                            Text(verbatim: data.dateText).font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        TripStatsView(stats: data.stats)

                        OrganizerView(name: data.organizerName, initials: data.organizerInitials)

                        if viewModel
                            .isPointsLoading
                        {
                            TripPointsView(attractions: data.placeholderAttractions)
                                .redacted(reason: .placeholder)
                        } else if !data.attractions
                            .isEmpty
                        {
                            TripPointsView(attractions: data.attractions)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(EdgeInsets(
                        top: Spacing.lg, leading: Spacing.md, bottom: Spacing.lg,
                        trailing: Spacing.md
                    ))

                }.ignoresSafeArea(edges: .top).background(Color(.systemGroupedBackground))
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

private struct StatusChip: View {
    let value: String

    var body: some View {
        Text(verbatim: value).lineLimit(1)
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, Spacing.xxs)
            .foregroundStyle(.secondary)
            .background(
                Color(.fill),
                in: RoundedRectangle(cornerRadius: Radius.chip)
            )
    }
}

#Preview("Without preview") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: nil),
        service: MockTripsService()
    )
}

#Preview("With preview (Light)") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: .preview),
        service: MockTripsService()
    )
}

#Preview("With preview (Dark)") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: .preview),
        service: MockTripsService()
    ).preferredColorScheme(.dark)
}

#Preview("Loading (Light)") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: .preview),
        service: MockTripsService(behavior: .loading)
    )
}

#Preview("Loading (Dark)") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: .preview),
        service: MockTripsService(behavior: .loading)
    ).preferredColorScheme(.dark)
}

#Preview("Error (Light)") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: .preview),
        service: MockTripsService(
            behavior: .failure(.transport(URLError(.notConnectedToInternet))),
            delay: .seconds(3)
        )
    )
}

#Preview("Error (Dark)") {
    TripDetailView(
        route: TripRoute(slug: Trip.preview.slug, preview: .preview),
        service: MockTripsService(
            behavior: .failure(.transport(URLError(.notConnectedToInternet)))
        )
    ).preferredColorScheme(.dark)
}
