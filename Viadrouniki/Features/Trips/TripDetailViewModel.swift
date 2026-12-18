import Foundation
import Observation

@Observable
final class TripDetailViewModel {
    private(set) var state: LoadState<Trip> = .idle
    private let slug: String
    private let preview: Trip?
    private let service: any TripsService

    var trip: Trip? {
        switch state {
        case .idle:
            preview
        case let .loaded(fullTrip):
            fullTrip
        case .loading:
            preview
        case .failed:
            preview
        }
    }

    var loadError: LoadError? {
        switch state {
        case .idle:
            nil
        case .loaded:
            nil
        case .loading:
            nil
        case let .failed(error):
            error
        }
    }

    var isPointsLoading: Bool {
        switch state {
        case .idle:
            true
        case .loaded:
            false
        case .loading:
            true
        case .failed:
            false
        }
    }

    init(slug: String, preview: Trip?, service: any TripsService) {
        self.slug = slug
        self.preview = preview
        self.service = service
    }

    func load() async {
        state = .loading

        do {
            let fullTrip = try await service.fetchTrip(slug: slug)
            state = .loaded(fullTrip)
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(LoadError(error))
        }
    }
}
