import Foundation

nonisolated enum TripStatus: String, Decodable {
    case completed
    case unknown

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        self = TripStatus(rawValue: raw) ?? .unknown
    }
}
