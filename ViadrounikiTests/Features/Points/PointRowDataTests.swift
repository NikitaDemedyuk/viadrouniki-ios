import Testing
@testable import Viadrouniki

struct PointRowDataTests {
    @Test func zeroTripsShowsTypeAndAddress() {
        #expect(PointRowData.makeSubtitle(
            typeName: "Музей",
            tripsCount: 0,
            address: "Дукора, Агрогородок (ранее деревня), Пуховичский район, Минская область"
        ) == "Музей · Дукора, Агрогородок (ранее деревня), Пуховичский район, Минская область")
    }

    @Test func positiveTripsCountShowsTypeAndTrips() {
        #expect(PointRowData.makeSubtitle(
            typeName: "Музей",
            tripsCount: 3,
            address: "Дукора, Агрогородок (ранее деревня), Пуховичский район, Минская область"
        ) == "Музей · 3 trips")
    }

    @Test func emptyAddressShowsOnlyType() {
        #expect(PointRowData.makeSubtitle(typeName: "Музей", tripsCount: 0, address: "") == "Музей")
    }

    @Test func missingTypeShowsOnlyAddress() {
        #expect(PointRowData.makeSubtitle(
            typeName: nil,
            tripsCount: 0,
            address: "Дукора, Агрогородок (ранее деревня), Пуховичский район, Минская область"
        ) == "Дукора, Агрогородок (ранее деревня), Пуховичский район, Минская область")
    }

    @Test func nothingToShowReturnsNil() {
        #expect(PointRowData.makeSubtitle(typeName: nil, tripsCount: 0, address: "") == nil)
    }

    @Test func tripsWordMatchesCount() {
        #expect(PointRowData
            .makeSubtitle(typeName: "Музей", tripsCount: 1, address: "") == "Музей · 1 trip")
    }
}
