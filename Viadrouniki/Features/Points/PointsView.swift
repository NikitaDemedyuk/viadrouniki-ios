import SwiftUI

struct PointsView: View {
    @State private var viewModel: PointsViewModel

    init(pointsService: any PointsService) {
        _viewModel = State(initialValue: PointsViewModel(service: pointsService))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView()
                case let .loaded(content):
                    if content.points.items.isEmpty {
                        if content.query.isEmpty {
                            ContentUnavailableView {
                                Label("No points yet", systemImage: "mappin.and.ellipse")
                            } description: {
                                Text("Check back later.")
                            }
                        } else {
                            ContentUnavailableView.search(text: content.query)
                        }

                    } else {
                        List {
                            ForEach(content.points.items) { point in
                                VStack(alignment: .leading) {
                                    Text(point.name)
                                    if let type = point.type {
                                        Text(type.name).font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .onAppear {
                                    Task {
                                        await viewModel.loadMore(after: point)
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
                                Section {
                                    ErrorBanner(message: error.message) {
                                        Task {
                                            if let last = content.points.items.last {
                                                await viewModel.loadMore(after: last)
                                            }
                                        }
                                    }
                                    .listRowInsets(EdgeInsets())
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                }
                            }
                        }.listSectionSpacing(Spacing.sm)
                    }
                case let .failed(error):
                    LoadErrorView(title: "Couldn't load points", message: error.message) {
                        Task { await viewModel.loadFirstPage() }
                    }
                }
            }
            .task(id: viewModel.search) {
                await viewModel.searchChanged()
            }
            .navigationTitle("Points")
            .searchable(
                text: $viewModel.search,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search points"
            )
        }
    }
}

#Preview("Loaded (Light)") {
    PointsView(pointsService: MockPointsService())
}

#Preview("Loaded (Dark)") {
    PointsView(pointsService: MockPointsService()).preferredColorScheme(.dark)
}

#Preview("Error") {
    PointsView(
        pointsService: MockPointsService(
            behavior: .failure(.transport(URLError(.notConnectedToInternet)))
        )
    )
}

#Preview("Empty") {
    PointsView(pointsService: MockPointsService(behavior: .empty))
}

#Preview("Loading (Light)") {
    PointsView(pointsService: MockPointsService(behavior: .loading))
}

#Preview("Loading (Dark)") {
    PointsView(pointsService: MockPointsService(behavior: .loading)).preferredColorScheme(.dark)
}
