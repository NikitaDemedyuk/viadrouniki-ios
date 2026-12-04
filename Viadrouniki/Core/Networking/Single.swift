import Foundation

nonisolated struct Single<T: Decodable>: Decodable {
    let data: T
}
