import Foundation
import Testing
@testable import Viadrouniki

struct PointDecodingTests {
    @Test func decodesPointsList() throws {
        let data = try loadFixture("points-list")
        let points = try JSONDecoder.api.decode(Paginated<Point>.self, from: data).data
        #expect(points.count == 3)

        let point1 = try #require(points.first)
        #expect(point1.slug == "zubr")
        #expect(point1.latitude == 53.29961)
        #expect(point1.longitude == 26.368282)
        #expect(point1.type?.name == "Памятник")
        #expect(point1.mainPhoto?.id == 1946)
        #expect(point1.shortDescription == "апра")

        let point3 = try #require(points.last)
        #expect(point3.mainPhoto == nil)
        #expect(point3.shortDescription == nil)
        #expect(point3.tripsCount == 1)
    }
}
