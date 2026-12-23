import Foundation

nonisolated struct PagedList<Item: Identifiable & Decodable> {
    private(set) var items: [Item] = []
    private(set) var meta: PageMeta?

    var hasMore: Bool {
        meta?.hasNextPage ?? false
    }

    mutating func append(_ page: Paginated<Item>) {
        var indexByID: [Item.ID: Int] = [:]

        for (position, item) in items.enumerated() {
            indexByID[item.id] = position
        }

        for element in page.data {
            if let index = indexByID[element.id] {
                items[index] = element
            } else {
                items.append(element)
                indexByID[element.id] = items.count - 1
            }
        }

        meta = page.meta
    }
}

nonisolated extension PagedList: Equatable where Item: Equatable {}
nonisolated extension PagedList: Sendable where Item: Sendable {}
nonisolated extension PagedList {
    init(items: [Item]) {
        self.items = items
    }
}
