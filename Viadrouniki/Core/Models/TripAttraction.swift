import Foundation

nonisolated struct TripAttraction: Decodable, Hashable, Identifiable {
    let id: Int
    let pointId: Int
    let name: String
    let slug: String
    let latitude: Double
    let longitude: Double
    let sortOrder: Int
    let type: AttractionType?

    private enum CodingKeys: String, CodingKey {
        case id = "tripAttractionId"
        case pointId = "id"
        case name
        case slug
        case latitude
        case longitude
        case sortOrder
        case type
    }
}
