import Testing
@testable import Viadrouniki

private struct TestItem: Identifiable, Decodable, Equatable {
    let id: Int
    let title: String
}

private func makePage(_ items: [TestItem], current: Int, last: Int) -> Paginated<TestItem> {
    Paginated(data: items, meta: PageMeta(currentPage: current, lastPage: last, total: items.count))
}

struct PagedListTests {
    @Test func emptyListHasNoMore() {
        let list = PagedList<TestItem>()

        #expect(list.items.isEmpty)
        #expect(list.hasMore == false)
    }

    @Test func firstPage() {
        var list = PagedList<TestItem>()

        let page = makePage(
            [TestItem(id: 1, title: "a"), TestItem(id: 2, title: "b")],
            current: 1,
            last: 3
        )
        list.append(page)
        #expect(list.items == [TestItem(id: 1, title: "a"), TestItem(id: 2, title: "b")])
        #expect(list.hasMore)
    }

    @Test func secondPageAppendsToEnd() {
        var list = PagedList<TestItem>()

        let page1 = makePage(
            [TestItem(id: 1, title: "a"), TestItem(id: 2, title: "b")],
            current: 1,
            last: 3
        )
        list.append(page1)

        let page2 = makePage(
            [TestItem(id: 3, title: "c"), TestItem(id: 4, title: "d")],
            current: 2,
            last: 3
        )
        list.append(page2)

        #expect(list.items == [
            TestItem(id: 1, title: "a"),
            TestItem(id: 2, title: "b"),
            TestItem(id: 3, title: "c"),
            TestItem(id: 4, title: "d")
        ])
        #expect(list.hasMore)
    }

    @Test func lastPageHasNoMore() {
        var list = PagedList<TestItem>()

        let page1 = makePage(
            [TestItem(id: 1, title: "a"), TestItem(id: 2, title: "b")],
            current: 1,
            last: 3
        )
        list.append(page1)
        #expect(list.hasMore)

        let page3 = makePage([TestItem(id: 3, title: "c")], current: 3, last: 3)
        list.append(page3)
        #expect(!list.hasMore)
    }

    @Test func duplicateIsReplacedInPlace() {
        var list = PagedList<TestItem>()

        let page1 = makePage(
            [TestItem(id: 1, title: "a"), TestItem(id: 2, title: "b")],
            current: 1,
            last: 3
        )
        list.append(page1)

        let page2 = makePage(
            [TestItem(id: 2, title: "b2"), TestItem(id: 3, title: "c")],
            current: 2,
            last: 3
        )
        list.append(page2)

        #expect(list.items == [
            TestItem(id: 1, title: "a"),
            TestItem(id: 2, title: "b2"),
            TestItem(id: 3, title: "c")
        ])
        #expect(list.hasMore)
    }

    @Test func emptyPageKeepsItemsAndUpdatesMeta() {
        var list = PagedList<TestItem>()

        let page1 = makePage(
            [TestItem(id: 1, title: "a"), TestItem(id: 2, title: "b")],
            current: 1,
            last: 3
        )
        list.append(page1)

        let page3 = makePage([], current: 3, last: 3)
        list.append(page3)

        #expect(list.items == [TestItem(id: 1, title: "a"), TestItem(id: 2, title: "b")])
        #expect(!list.hasMore)
    }
}
