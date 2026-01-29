//
//  Trip.swift
//  Zengravity
//

import Foundation
import GRDB

/// Represents a travel trip that can be shared with collaborators.
struct Trip: Identifiable, Equatable, Sendable, Hashable, Codable {
    var id: UUID
    var title: String
    var inviteCode: String
    var createdAt: Date
    var updatedAt: Date      // LWW conflict resolution timestamp
    var dirtyFlag: Bool      // True if local changes need sync
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case inviteCode = "invite_code"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case dirtyFlag = "dirty_flag"
    }

    
    init(
        id: UUID = UUID(),
        title: String,
        inviteCode: String = UUID().uuidString.prefix(8).lowercased().description,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        dirtyFlag: Bool = true
    ) {
        self.id = id
        self.title = title
        self.inviteCode = inviteCode
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.dirtyFlag = dirtyFlag
    }
    
    // Manual Codable implementation to handle potential null dirty_flag from Supabase
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        inviteCode = try container.decode(String.self, forKey: .inviteCode)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        // Handle null/missing dirty_flag by defaulting to false (clean)
        dirtyFlag = try container.decodeIfPresent(Bool.self, forKey: .dirtyFlag) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(inviteCode, forKey: .inviteCode)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(dirtyFlag, forKey: .dirtyFlag)
    }
}

extension Trip: FetchableRecord, PersistableRecord {
    static let databaseTableName = "trips"
    
    enum Columns: String, ColumnExpression {
        case id
        case title
        case inviteCode = "invite_code"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case dirtyFlag = "dirty_flag"
    }
    
    init(row: Row) throws {
        id = row[Columns.id]
        title = row[Columns.title]
        inviteCode = row[Columns.inviteCode]
        createdAt = row[Columns.createdAt]
        updatedAt = row[Columns.updatedAt]
        dirtyFlag = row[Columns.dirtyFlag]
    }
    
    func encode(to container: inout PersistenceContainer) throws {
        container[Columns.id] = id
        container[Columns.title] = title
        container[Columns.inviteCode] = inviteCode
        container[Columns.createdAt] = createdAt
        container[Columns.updatedAt] = updatedAt
        container[Columns.dirtyFlag] = dirtyFlag
    }
}
