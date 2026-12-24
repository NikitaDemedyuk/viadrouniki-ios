import CoreData
import Foundation

nonisolated struct CoreDataTripsStorage: TripsStorage {
    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Viadrouniki")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("\(error)")
            }
        }
    }

    func loadTrips() async throws -> [Trip] {
        let context = container.newBackgroundContext()
        return try await context.perform {
            let request: NSFetchRequest<TripEntity> = TripEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(key: "index", ascending: true)]
            let entities = try context.fetch(request)
            return entities.compactMap { entity -> Trip? in
                guard let title = entity.title,
                      let subtitle = entity.subtitle,
                      let slug = entity.slug,
                      let tripDescription = entity.tripDescription,
                      let startDate = entity.startDate,
                      let meetingPoint = entity.meetingPoint,
                      let meetingTime = entity.meetingTime,
                      let status = entity.status,
                      let userName = entity.userName,
                      let userFirstName = entity.userFirstName,
                      let userLastName = entity.userLastName,
                      let mainPhotoUrl = entity.mainPhotoUrl,
                      let mainPhotoUrlMobile = entity.mainPhotoUrlMobile
                else {
                    return nil
                }

                let user = TripOrganizer(
                    id: Int(entity.userId),
                    name: userName,
                    firstName: userFirstName,
                    lastName: userLastName,
                    instagram: entity.userInstagram
                )
                let mainPhoto = MainPhoto(
                    id: Int(entity.mainPhotoId),
                    url: mainPhotoUrl,
                    urlMobile: mainPhotoUrlMobile,
                    alt: entity.mainPhotoAlt
                )

                return Trip(
                    id: Int(entity.id),
                    title: title,
                    subtitle: subtitle,
                    number: Int(entity.number),
                    slug: slug,
                    tripDescription: tripDescription,
                    routeLengthKm: entity.routeLengthKm?.intValue,
                    startDate: startDate,
                    endDate: entity.endDate,
                    meetingPoint: meetingPoint,
                    meetingTime: meetingTime,
                    status: TripStatus(rawValue: status) ?? .unknown,
                    currentParticipants: Int(entity.currentParticipants),
                    attractionsCount: Int(entity.attractionsCount),
                    user: user,
                    mainPhoto: mainPhoto,
                    photos: nil,
                    attractions: nil
                )
            }
        }
    }

    func replaceTrips(with trips: [Trip]) async throws {
        let context = container.newBackgroundContext()
        try await context.perform {
            let request: NSFetchRequest<TripEntity> = TripEntity.fetchRequest()
            let oldTrips = try context.fetch(request)
            for trip in oldTrips {
                context.delete(trip)
            }

            for (index, trip) in trips.enumerated() {
                let entity = TripEntity(context: context)
                entity.index = Int64(index)
                entity.id = Int64(trip.id)
                entity.title = trip.title
                entity.subtitle = trip.subtitle
                entity.number = Int64(trip.number)
                entity.slug = trip.slug
                entity.tripDescription = trip.tripDescription
                entity.routeLengthKm = trip.routeLengthKm.map { NSNumber(value: $0) }
                entity.startDate = trip.startDate
                entity.endDate = trip.endDate
                entity.meetingPoint = trip.meetingPoint
                entity.meetingTime = trip.meetingTime
                entity.status = trip.status.rawValue
                entity.currentParticipants = Int64(trip.currentParticipants)
                entity.attractionsCount = Int64(trip.attractionsCount)

                entity.userId = Int64(trip.user.id)
                entity.userName = trip.user.name
                entity.userFirstName = trip.user.firstName
                entity.userLastName = trip.user.lastName
                entity.userInstagram = trip.user.instagram

                entity.mainPhotoId = Int64(trip.mainPhoto.id)
                entity.mainPhotoUrl = trip.mainPhoto.url
                entity.mainPhotoUrlMobile = trip.mainPhoto.urlMobile
                entity.mainPhotoAlt = trip.mainPhoto.alt
            }

            try context.save()
        }
    }
}
