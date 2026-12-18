import Foundation

nonisolated struct TripRoute: Hashable {
    let slug: String
    let preview: Trip?

    static func == (lhs: TripRoute, rhs: TripRoute) -> Bool {
        lhs.slug == rhs.slug
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(slug)
    }
}
