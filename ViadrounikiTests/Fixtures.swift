import Foundation
import Testing
@testable import Viadrouniki

private final class FixturesBundleAnchor {}

func loadFixture(_ name: String) throws -> Data {
    let url = try #require(
        Bundle(for: FixturesBundleAnchor.self).url(
            forResource: name,
            withExtension: "json"
        )
    )
    return try Data(contentsOf: url)
}

struct DetailResponse: Decodable { let data: Trip }

struct ListResponse: Decodable { let data: [Trip] }
