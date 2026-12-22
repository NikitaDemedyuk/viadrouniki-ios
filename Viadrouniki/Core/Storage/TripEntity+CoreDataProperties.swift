public import CoreData
public import Foundation

public typealias TripEntityCoreDataPropertiesSet = NSSet

public nonisolated extension TripEntity {
    @nonobjc class func fetchRequest() -> NSFetchRequest<TripEntity> {
        NSFetchRequest<TripEntity>(entityName: "TripEntity")
    }

    @NSManaged nonisolated var attractionsCount: Int64
    @NSManaged nonisolated var currentParticipants: Int64
    @NSManaged nonisolated var endDate: Date?
    @NSManaged nonisolated var id: Int64
    @NSManaged nonisolated var index: Int64
    @NSManaged nonisolated var mainPhotoAlt: String?
    @NSManaged nonisolated var mainPhotoId: Int64
    @NSManaged nonisolated var mainPhotoUrl: URL?
    @NSManaged nonisolated var mainPhotoUrlMobile: URL?
    @NSManaged nonisolated var meetingPoint: String?
    @NSManaged nonisolated var meetingTime: String?
    @NSManaged nonisolated var number: Int64
    @NSManaged nonisolated var routeLengthKm: NSNumber?
    @NSManaged nonisolated var slug: String?
    @NSManaged nonisolated var startDate: Date?
    @NSManaged nonisolated var status: String?
    @NSManaged nonisolated var subtitle: String?
    @NSManaged nonisolated var title: String?
    @NSManaged nonisolated var tripDescription: String?
    @NSManaged nonisolated var userFirstName: String?
    @NSManaged nonisolated var userId: Int64
    @NSManaged nonisolated var userInstagram: String?
    @NSManaged nonisolated var userLastName: String?
    @NSManaged nonisolated var userName: String?
}

nonisolated extension TripEntity: Identifiable {}
