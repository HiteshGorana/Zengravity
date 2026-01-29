//
//  ItineraryItem.swift
//  Zengravity
//

import Foundation
import GRDB

/// Represents an activity or event in a trip's itinerary.
struct ItineraryItem: Identifiable, Equatable, Sendable, Hashable, Codable {
    var id: UUID
    var tripId: UUID
    var startTime: Date
    var title: String
    var description: String
    var locationLat: Double?
    var locationLng: Double?
    var lastModifiedBy: UUID?
    
    // Sync tracking fields
    var updatedAt: Date      // LWW conflict resolution timestamp
    var dirtyFlag: Bool      // True if local changes need sync
    var deletedAt: Date?     // For soft deletion
    
    enum CodingKeys: String, CodingKey {
        case id
        case tripId = "trip_id"
        case startTime = "start_time"
        case title
        case description
        case locationLat = "location_lat"
        case locationLng = "location_lng"
        case lastModifiedBy = "last_modified_by"
        case updatedAt = "updated_at"
        case dirtyFlag = "dirty_flag"
        case deletedAt = "deleted_at"
    }

    
    init(

        id: UUID = UUID(),
        tripId: UUID,
        startTime: Date,
        title: String,
        description: String = "",
        locationLat: Double? = nil,
        locationLng: Double? = nil,
        lastModifiedBy: UUID? = nil,
        updatedAt: Date = Date(),
        dirtyFlag: Bool = true,
        deletedAt: Date? = nil
    ) {
        self.id = id
        self.tripId = tripId
        self.startTime = startTime
        self.title = title
        self.description = description
        self.locationLat = locationLat
        self.locationLng = locationLng
        self.lastModifiedBy = lastModifiedBy
        self.updatedAt = updatedAt
        self.dirtyFlag = dirtyFlag
        self.deletedAt = deletedAt
    }
    
    // Manual Codable implementation to handle potential null dirty_flag from Supabase
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        tripId = try container.decode(UUID.self, forKey: .tripId)
        startTime = try container.decode(Date.self, forKey: .startTime)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        locationLat = try container.decodeIfPresent(Double.self, forKey: .locationLat)
        locationLng = try container.decodeIfPresent(Double.self, forKey: .locationLng)
        lastModifiedBy = try container.decodeIfPresent(UUID.self, forKey: .lastModifiedBy)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        // Handle null/missing dirty_flag by defaulting to false (clean)
        dirtyFlag = try container.decodeIfPresent(Bool.self, forKey: .dirtyFlag) ?? false
        deletedAt = try container.decodeIfPresent(Date.self, forKey: .deletedAt)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(tripId, forKey: .tripId)
        try container.encode(startTime, forKey: .startTime)
        try container.encode(title, forKey: .title)
        try container.encode(description, forKey: .description)
        try container.encode(locationLat, forKey: .locationLat)
        try container.encode(locationLng, forKey: .locationLng)
        try container.encode(lastModifiedBy, forKey: .lastModifiedBy)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(dirtyFlag, forKey: .dirtyFlag)
        try container.encode(deletedAt, forKey: .deletedAt)
    }
    
    /// Creates a copy with updated timestamp and dirty flag set
    func withUpdatedTimestamp() -> ItineraryItem {
        var copy = self
        copy.updatedAt = Date()
        copy.dirtyFlag = true
        return copy
    }
}

extension ItineraryItem: FetchableRecord, PersistableRecord {
    static let databaseTableName = "itinerary_items"
    
    enum Columns: String, ColumnExpression {
        case id
        case tripId = "trip_id"
        case startTime = "start_time"
        case title
        case description
        case locationLat = "location_lat"
        case locationLng = "location_lng"
        case lastModifiedBy = "last_modified_by"
        case updatedAt = "updated_at"
        case dirtyFlag = "dirty_flag"
        case deletedAt = "deleted_at"
    }
    
    init(row: Row) throws {
        id = row[Columns.id]
        tripId = row[Columns.tripId]
        startTime = row[Columns.startTime]
        title = row[Columns.title]
        description = row[Columns.description]
        locationLat = row[Columns.locationLat]
        locationLng = row[Columns.locationLng]
        lastModifiedBy = row[Columns.lastModifiedBy]
        updatedAt = row[Columns.updatedAt]
        dirtyFlag = row[Columns.dirtyFlag]
        deletedAt = row[Columns.deletedAt]
    }
    
    func encode(to container: inout PersistenceContainer) throws {
        container[Columns.id] = id
        container[Columns.tripId] = tripId
        container[Columns.startTime] = startTime
        container[Columns.title] = title
        container[Columns.description] = description
        container[Columns.locationLat] = locationLat
        container[Columns.locationLng] = locationLng
        container[Columns.lastModifiedBy] = lastModifiedBy
        container[Columns.updatedAt] = updatedAt
        container[Columns.dirtyFlag] = dirtyFlag
        container[Columns.deletedAt] = deletedAt
    }
}
