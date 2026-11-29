import Foundation
import Testing
@testable import Viadrouniki

private struct DetailResponse: Decodable {
    let data: Trip
}

struct PhotoDecodingTests {
    @Test func decodesPhotosFromTripDetail() throws {
        let data = try loadFixture("trip-detail")
        let response = try JSONDecoder.api.decode(DetailResponse.self, from: data)

        let mainPhoto = response.data.mainPhoto
        #expect(mainPhoto.id == 7920)

        let photos = try #require(response.data.photos)
        #expect(photos.count == 1)

        let photo = try #require(photos.first)
        #expect(photo.id == 1547)
        #expect(photo.mediaId == 7920)
        #expect(photo.isMain)
        #expect(mainPhoto.id == photo.mediaId)

        let expectedURL = "https://api.viadrouniki.by/storage/trips/91/klUsQ5ihSjqGREfjUV4odPWFsSmzds3GdxBIK4L6_mobile.jpg"
        #expect(photo.urlMobile.absoluteString == expectedURL)
    }
}
