//
//  Trip.swift
//  Zengravity
//

import Foundation
import GRDB

/// Represents a travel trip that can be shared with collaborators.
struct Trip: Identifiable, Equatable, Sendable, Hashable {
    var id: UUID
    var title: String
    var inviteCode: String
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        title: String,
        inviteCode: String = UUID().uuidString.prefix(8).lowercased().description,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.inviteCode = inviteCode
        self.createdAt = createdAt
    }
}

extension Trip: FetchableRecord, PersistableRecord {
    static let databaseTableName = "trips"
    
    enum Columns: String, ColumnExpression {
        case id
        case title
        case inviteCode = "invite_code"
        case createdAt = "created_at"
    }
    
    init(row: Row) throws {
        id = row[Columns.id]
        title = row[Columns.title]
        inviteCode = row[Columns.inviteCode]
        createdAt = row[Columns.createdAt]
    }
    
    func encode(to container: inout PersistenceContainer) throws {
        container[Columns.id] = id
        container[Columns.title] = title
        container[Columns.inviteCode] = inviteCode
        container[Columns.createdAt] = createdAt
    }
}
