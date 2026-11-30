import Foundation

nonisolated struct PageMeta: Decodable, Hashable {
    let currentPage: Int
    let lastPage: Int
    let total: Int

    var hasNextPage: Bool {
        currentPage < lastPage
    }
}
