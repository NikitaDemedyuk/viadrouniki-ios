import Foundation

nonisolated struct MainPhoto: Decodable, Hashable, Identifiable {
    let id: Int
    let url: URL
    let urlMobile: URL
    let alt: String?
}
