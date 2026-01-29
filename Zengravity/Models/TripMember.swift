//
//  TripMember.swift
//  Zengravity
//
//  Represents a person participating in a trip.
//

import Foundation
import GRDB

struct TripMember: Identifiable, Equatable, Hashable, Codable, Sendable {
    var id: UUID
    var tripId: UUID
    var name: String
    var isCurrentUser: Bool // true if this represents the device owner
    
    // Sync tracking (minimal for now)
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        tripId: UUID,
        name: String,
        isCurrentUser: Bool = false,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.tripId = tripId
        self.name = name
        self.isCurrentUser = isCurrentUser
        self.updatedAt = updatedAt
    }
}

extension TripMember: FetchableRecord, PersistableRecord {
    static let databaseTableName = "trip_members"
    
    enum Columns: String, ColumnExpression {
        case id, tripId, name, isCurrentUser, updatedAt
    }
}
