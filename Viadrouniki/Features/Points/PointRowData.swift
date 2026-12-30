import Foundation

nonisolated enum PointRowData {
    static func makeSubtitle(typeName: String?, tripsCount: Int, address: String) -> String? {
        let detail: String? = if tripsCount > 0 {
            makeTripsText(tripsCount)
        } else {
            address.isEmpty ? nil : address
        }

        let parts = [typeName, detail].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private static func makeTripsText(_ count: Int) -> String {
        count == 1 ? "1 trip" : "\(count) trips"
    }
}
