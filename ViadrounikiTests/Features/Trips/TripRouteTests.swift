import Foundation
import Testing
@testable import Viadrouniki

struct TripRouteTests {
    @Test func routesWithSameSlugAreEqualRegardlessOfPreview() throws {
        let data = try loadFixture("trip-detail")
        let response = try JSONDecoder.api.decode(Single<Trip>.self, from: data)

        let route1 = TripRoute(slug: response.data.slug, preview: response.data)
        let route2 = TripRoute(slug: response.data.slug, preview: nil)
        #expect(route1 == route2)
        #expect(route1.hashValue == route2.hashValue)
    }

    @Test func routesWithDifferentSlugsAreNotEqual() {
        let route1 = TripRoute(slug: "a", preview: nil)
        let route2 = TripRoute(slug: "b", preview: nil)
        #expect(route1 != route2)
    }
}
