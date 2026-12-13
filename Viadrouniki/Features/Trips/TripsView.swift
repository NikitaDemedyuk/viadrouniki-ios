import SwiftUI

struct TripsView: View {
    @State private var viewModel: TripsViewModel
    private let tripsService: any TripsService

    private let rowInsets = EdgeInsets(
        top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md
    )

    init(tripsService: any TripsService) {
        self.tripsService = tripsService
        _viewModel = State(initialValue: TripsViewModel(service: tripsService))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle:
                    Text("idle")
                case .loading:
                    ProgressView()
                case let .loaded(content):
                    if content.trips.items.isEmpty {
                        emptyView
                    } else {
                        list(for: content)
                    }
                case let .failed(error):
                    errorView(error)
                }
            }.background(Color(.systemGroupedBackground))
                .navigationTitle("Trips")
                .task {
                    if case .idle = viewModel.state {
                        await viewModel.loadFirstPage()
                    }
                }.navigationDestination(for: TripRoute.self, destination: {
                    route in TripDetailView(route: route, service: tripsService)
                })
        }
    }

    private func list(for content: TripsContent) -> some View {
        List {
            if let error = content.refreshError {
                TripsErrorBanner(message: error.message) {
                    Task {
                        await viewModel.refresh()
                    }
                }.listRowInsets(rowInsets)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }

            ForEach(content.trips.items) { trip in
                NavigationLink(value: TripRoute(slug: trip.slug, preview: trip)) {
                    TripCardView(data: TripCardData(trip: trip))
                }.listRowInsets(rowInsets)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear).onAppear {
                        Task {
                            await viewModel.loadMore(after: trip)
                        }
                    }
            }

            if case .loading = content.loadMoreState {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }

            if case let .failed(error) = content.loadMoreState {
                TripsErrorBanner(message: error.message) {
                    Task {
                        if let last = content.trips.items.last {
                            await viewModel.loadMore(after: last)
                        }
                    }
                }
                .listRowInsets(rowInsets)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
        }.scrollContentBackground(.hidden)
            .listStyle(.plain)
            .listRowSpacing(Spacing.sm)
            .refreshable {
                await viewModel.refresh()
            }
    }

    private func errorView(_ error: LoadError) -> some View {
        ContentUnavailableView {
            Label("Couldn't load trips", systemImage: "exclamationmark.triangle")
        } description: {
            Text(verbatim: error.message)
        } actions: {
            Button("Retry") {
                Task {
                    await viewModel.loadFirstPage()
                }
            }
            .buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
        }
    }

    private var emptyView: some View {
        ContentUnavailableView {
            Label("No trips yet", systemImage: "map")
        } description: {
            Text("Check back later.")
        }
    }
}

private struct TripsErrorBanner: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "exclamationmark.circle").foregroundStyle(Color("error"))
            Text(verbatim: message)
                .frame(maxWidth: .infinity, alignment: .leading)
                .font(.subheadline)
            Button("Retry") {
                onRetry()
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: Radius.card)
        )
    }
}

#Preview("Loaded (Light)") {
    TripsView(tripsService: MockTripsService())
}

#Preview("Loaded (Dark)") {
    TripsView(tripsService: MockTripsService()).preferredColorScheme(.dark)
}

#Preview("Error") {
    TripsView(
        tripsService: MockTripsService(
            behavior: .failure(.transport(URLError(.notConnectedToInternet)))
        )
    )
}

#Preview("Empty") {
    TripsView(tripsService: MockTripsService(behavior: .empty))
}

#Preview("Loading") {
    TripsView(tripsService: MockTripsService(behavior: .loading))
}

#Preview("Banner") {
    TripsErrorBanner(
        message: "Check your internet connection and try again.",
        onRetry: {
            print("Pressed")
        }
    )
}
