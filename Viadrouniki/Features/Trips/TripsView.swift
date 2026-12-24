import SwiftUI

struct TripsView: View {
    @State private var viewModel: TripsViewModel
    private let tripsService: any TripsService

    private let rowInsets = EdgeInsets(
        top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md
    )

    init(tripsService: any TripsService, tripsStorage: (any TripsStorage)? = nil) {
        self.tripsService = tripsService
        _viewModel = State(initialValue: TripsViewModel(
            service: tripsService,
            storage: tripsStorage
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                Group {
                    switch viewModel.state {
                    case .idle, .loading:
                        loadingList()
                    case let .loaded(content):
                        if content.trips.items.isEmpty {
                            emptyView
                        } else {
                            list(for: content)
                        }
                    case let .failed(error):
                        LoadErrorView(title: "Couldn't load trips", message: error.message) {
                            Task { await viewModel.loadFirstPage() }
                        }
                    }
                }
            }.toolbar {
                Menu {
                    Picker("Sort", selection: $viewModel.sortOrder) {
                        Text("Oldest first").tag(TripSortOrder.asc)
                        Text("Newest first").tag(TripSortOrder.desc)
                    }
                } label: {
                    Label("Sort", systemImage: "arrow.up.arrow.down")
                }.disabled(!viewModel.canSort)
            }.navigationTitle("Trips")
                .onChange(of: viewModel.sortOrder) {
                    Task {
                        await viewModel.loadAfterSortOrderChanged()
                    }
                }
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
                ZStack {
                    TripCardView(data: TripCardData(trip: trip)).id(viewModel.reconnectCount)

                    NavigationLink(value: TripRoute(slug: trip.slug, preview: trip)) {
                        EmptyView()
                    }.opacity(0)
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

    private func loadingList() -> some View {
        List {
            ForEach(0 ..< 3, id: \.self) { _ in
                TripCardView(data: .placeholder)
            }.listRowInsets(rowInsets)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
        }.scrollContentBackground(.hidden)
            .listStyle(.plain)
            .listRowSpacing(Spacing.sm)
            .redacted(reason: .placeholder)
            .accessibilityLabel("Loading trips")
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

#Preview("Loading (Light)") {
    TripsView(tripsService: MockTripsService(behavior: .loading))
}

#Preview("Loading (Dark)") {
    TripsView(tripsService: MockTripsService(behavior: .loading)).preferredColorScheme(.dark)
}

#Preview("Banner") {
    TripsErrorBanner(
        message: "Check your internet connection and try again.",
        onRetry: {
            print("Pressed")
        }
    )
}
