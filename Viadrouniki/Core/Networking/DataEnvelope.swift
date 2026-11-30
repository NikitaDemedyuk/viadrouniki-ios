import Foundation

nonisolated struct DataEnvelope<T: Decodable>: Decodable {
    let data: T
}
