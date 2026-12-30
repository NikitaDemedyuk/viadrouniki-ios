import Foundation

nonisolated struct Point: Decodable, Hashable, Identifiable {
    let id: Int
    let name: String
    let slug: String
    let type: AttractionType?
    let address: String
    let shortDescription: String?
    let pointDescription: String
    let latitude: Double
    let longitude: Double
    let mainPhoto: MainPhoto?
    let tripsCount: Int

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case slug
        case type
        case address
        case shortDescription
        case pointDescription = "description"
        case latitude
        case longitude
        case mainPhoto
        case tripsCount
    }
}

nonisolated extension Point {
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        slug = try container.decode(String.self, forKey: .slug)
        type = try container.decodeIfPresent(AttractionType.self, forKey: .type)
        address = try container.decode(String.self, forKey: .address)
        shortDescription = try container.decodeIfPresent(String.self, forKey: .shortDescription)
        pointDescription = try container.decode(String.self, forKey: .pointDescription)
        mainPhoto = try container.decodeIfPresent(MainPhoto.self, forKey: .mainPhoto)
        tripsCount = try container.decode(Int.self, forKey: .tripsCount)

        let latitudeText = try container.decode(String.self, forKey: .latitude)
        guard let latitudeValue = Double(latitudeText) else {
            throw DecodingError.dataCorruptedError(
                forKey: .latitude,
                in: container,
                debugDescription: "Not a number: \(latitudeText)"
            )
        }
        latitude = latitudeValue

        let longitudeText = try container.decode(String.self, forKey: .longitude)
        guard let longitudeValue = Double(longitudeText) else {
            throw DecodingError.dataCorruptedError(
                forKey: .longitude,
                in: container,
                debugDescription: "Not a number: \(longitudeText)"
            )
        }
        longitude = longitudeValue
    }
}

nonisolated extension Point {
    static let placeholder = Point(
        id: 1369,
        name: "\"Па-першае, я з Пінска...\"",
        slug: "zubr",
        type: AttractionType(name: "Памятник"),
        address: "Петковичи, Барановичский район, Брестская область",
        shortDescription: "Скульптура зубра у дороги",
        pointDescription: "",
        latitude: 53.29961,
        longitude: 26.368282,
        mainPhoto: nil,
        tripsCount: 2
    )
}
