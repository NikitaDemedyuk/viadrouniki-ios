import Foundation
import Testing
@testable import Viadrouniki

struct TripStatusTests {
    @Test func unknownStatusDecodesToUnknown() throws {
        let json = #"["completed", "archived"]"#
        let data = try #require(json.data(using: .utf8))
        let statuses = try JSONDecoder().decode([TripStatus].self, from: data)
        #expect(statuses == [.completed, .unknown])
    }
}
