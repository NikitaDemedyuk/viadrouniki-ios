import Foundation

nonisolated struct PageEnvelope<T: Decodable>: Decodable {
    let data: [T]
    let meta: PageMeta
}
