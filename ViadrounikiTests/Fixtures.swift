import Foundation
import Testing
@testable import Viadrouniki

func loadFixture(_ name: String) throws -> Data {
    let url = try #require(Bundle.main.url(forResource: name, withExtension: "json"))
    return try Data(contentsOf: url)
}

struct DetailResponse: Decodable { let data: Trip }

struct ListResponse: Decodable { let data: [Trip] }
