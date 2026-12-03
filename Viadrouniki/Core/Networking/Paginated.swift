import Foundation

nonisolated struct Paginated<T: Decodable>: Decodable {
    let data: [T]
    let meta: PageMeta
}
