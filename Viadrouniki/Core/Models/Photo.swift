import Foundation

nonisolated struct Photo: Decodable, Hashable, Identifiable {
    let id: Int
    let mediaId: Int
    let url: URL
    let urlMobile: URL
    let alt: String?
    let isMain: Bool
    let sortOrder: Int
}
