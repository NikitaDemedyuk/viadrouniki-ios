import Foundation
import Testing

func loadFixture(_ name: String) throws -> Data {
    let url = try #require(Bundle.main.url(forResource: name, withExtension: "json"))
    return try Data(contentsOf: url)
}
