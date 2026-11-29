import Foundation

nonisolated struct TripOrganizer: Decodable, Hashable, Identifiable {
    let id: Int
    let name: String
    let firstName: String
    let lastName: String
    let instagram: String?
}
