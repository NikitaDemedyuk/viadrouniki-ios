#if DEBUG
    import Foundation

    extension Trip {
        static var preview: Trip {
            do {
                guard let url = Bundle.main.url(forResource: "trips-list", withExtension: "json")
                else {
                    fatalError("Missing fixture: trips-list")
                }
                let data = try Data(contentsOf: url)
                let decoded = try JSONDecoder.api.decode(Paginated<Trip>.self, from: data)

                if let trip = decoded.data.first {
                    return trip
                } else {
                    fatalError("Missing fixture: trips-list")
                }
            } catch {
                fatalError("Cannot load preview trip: \(error)")
            }
        }
    }
#endif
