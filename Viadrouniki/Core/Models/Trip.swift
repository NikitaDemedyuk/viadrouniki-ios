import Foundation

nonisolated struct Trip: Decodable, Hashable, Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let number: Int
    let slug: String
    let tripDescription: String
    let routeLengthKm: Int?
    let startDate: Date
    let endDate: Date?
    let meetingPoint: String
    let meetingTime: String
    let status: TripStatus
    let currentParticipants: Int
    let attractionsCount: Int
    let user: TripOrganizer
    let mainPhoto: MainPhoto
    let photos: [Photo]?
    let attractions: [TripAttraction]?

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case subtitle
        case number
        case slug
        case tripDescription = "description"
        case routeLengthKm
        case startDate
        case endDate
        case meetingPoint
        case meetingTime
        case status
        case currentParticipants
        case attractionsCount
        case user
        case mainPhoto
        case photos
        case attractions
    }
}
