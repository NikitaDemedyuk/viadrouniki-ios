import Foundation
import Testing
@testable import Viadrouniki

struct EnvelopeDecodingTests {
    @Test func decodesTripDetail() throws {
        let data = try loadFixture("trip-detail")
        let response = try JSONDecoder.api.decode(DataEnvelope<Trip>.self, from: data)
        #expect(response.data.slug == "vedra-73")
    }

    @Test func decodesPageMeta() throws {
        let data = try loadFixture("trips-list")
        let response = try JSONDecoder.api.decode(PageEnvelope<Trip>.self, from: data)
        #expect(response.data.count == 2)

        #expect(response.meta.currentPage == 1)
        #expect(response.meta.lastPage == 25)
        #expect(response.meta.total == 49)
        #expect(response.meta.hasNextPage)
    }

    @Test func decodesEmptyPage() throws {
        let data = try loadFixture("trips-empty")
        let response = try JSONDecoder.api.decode(PageEnvelope<Trip>.self, from: data)
        #expect(response.data.isEmpty)
        #expect(!response.meta.hasNextPage)
    }

    @Test func lastPageHasNoNextPage() {
        let pageMeta = PageMeta(currentPage: 25, lastPage: 25, total: 49)
        #expect(!pageMeta.hasNextPage)
    }
}
