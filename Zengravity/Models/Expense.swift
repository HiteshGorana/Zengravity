//
//  Expense.swift
//  Zengravity
//

import Foundation
import GRDB

/// Represents a travel expense for splitting among trip members.
struct Expense: Identifiable, Equatable, Sendable, Hashable, Codable {
    var id: UUID
    var tripId: UUID
    var amount: Decimal
    var payerId: UUID
    var currencyCode: String  // ISO 4217 (e.g., "USD", "EUR", "INR")
    var description: String
    var createdAt: Date
    var updatedAt: Date
    
    // Sync tracking
    var dirtyFlag: Bool
    var deletedAt: Date?     // For soft deletion
    
    // Splitting
    var splitStrategy: SplitStrategy
    var participantIds: [UUID]
    
    enum CodingKeys: String, CodingKey {
        case id
        case tripId = "trip_id"
        case amount
        case payerId = "payer_id"
        case currencyCode = "currency_code"
        case description
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case dirtyFlag = "dirty_flag"
        case deletedAt = "deleted_at"
        case splitStrategy = "split_strategy"
        case participantIds = "participant_ids"
    }

    
    init(
        id: UUID = UUID(),
        tripId: UUID,
        amount: Decimal,
        payerId: UUID,
        currencyCode: String = "USD",
        description: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        dirtyFlag: Bool = true,
        deletedAt: Date? = nil,
        splitStrategy: SplitStrategy = .equal,
        participantIds: [UUID] = []
    ) {
        self.id = id
        self.tripId = tripId
        self.amount = amount
        self.payerId = payerId
        self.currencyCode = currencyCode
        self.description = description
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.dirtyFlag = dirtyFlag
        self.deletedAt = deletedAt
        self.splitStrategy = splitStrategy
        self.participantIds = participantIds
    }

    
    // Manual Codable implementation to handle potential null dirty_flag from Supabase
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        tripId = try container.decode(UUID.self, forKey: .tripId)
        amount = try container.decode(Decimal.self, forKey: .amount)
        payerId = try container.decode(UUID.self, forKey: .payerId)
        currencyCode = try container.decode(String.self, forKey: .currencyCode)
        description = try container.decode(String.self, forKey: .description)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        // Handle null/missing dirty_flag by defaulting to false (clean)
        dirtyFlag = try container.decodeIfPresent(Bool.self, forKey: .dirtyFlag) ?? false
        deletedAt = try container.decodeIfPresent(Date.self, forKey: .deletedAt)
        splitStrategy = try container.decodeIfPresent(SplitStrategy.self, forKey: .splitStrategy) ?? .equal
        participantIds = try container.decodeIfPresent([UUID].self, forKey: .participantIds) ?? []
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(tripId, forKey: .tripId)
        try container.encode(amount, forKey: .amount)
        try container.encode(payerId, forKey: .payerId)
        try container.encode(currencyCode, forKey: .currencyCode)
        try container.encode(description, forKey: .description)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(dirtyFlag, forKey: .dirtyFlag)
        try container.encode(deletedAt, forKey: .deletedAt)
        try container.encode(splitStrategy, forKey: .splitStrategy)
        try container.encode(participantIds, forKey: .participantIds)
    }
}

extension Expense: FetchableRecord, PersistableRecord {
    static let databaseTableName = "expenses"
    
    enum Columns: String, ColumnExpression {
        case id
        case tripId = "trip_id"
        case amount
        case payerId = "payer_id"
        case currencyCode = "currency_code"
        case description
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case dirtyFlag = "dirty_flag"
        case deletedAt = "deleted_at"
        case splitStrategy = "split_strategy"
        case participantIds = "participant_ids"
    }
    
    init(row: Row) throws {
        id = row[Columns.id]
        tripId = row[Columns.tripId]
        amount = row[Columns.amount]
        payerId = row[Columns.payerId]
        currencyCode = row[Columns.currencyCode]
        description = row[Columns.description]
        createdAt = row[Columns.createdAt]
        updatedAt = row[Columns.updatedAt]
        dirtyFlag = row[Columns.dirtyFlag]
        deletedAt = row[Columns.deletedAt]
        
        let strategyData: Data? = row[Columns.splitStrategy]
        if let data = strategyData {
            splitStrategy = try JSONDecoder().decode(SplitStrategy.self, from: data)
        } else {
            splitStrategy = .equal
        }
        
        // Handling explicit JSON column decoding for participantIds
        if let idsData: Data = row[Columns.participantIds] {
             participantIds = try JSONDecoder().decode([UUID].self, from: idsData)
        } else {
             participantIds = []
        }
    }
    
    func encode(to container: inout PersistenceContainer) throws {
        container[Columns.id] = id
        container[Columns.tripId] = tripId
        container[Columns.amount] = amount
        container[Columns.payerId] = payerId
        container[Columns.currencyCode] = currencyCode
        container[Columns.description] = description
        container[Columns.createdAt] = createdAt
        container[Columns.updatedAt] = updatedAt
        container[Columns.dirtyFlag] = dirtyFlag
        container[Columns.deletedAt] = deletedAt
        
        let strategyData = try JSONEncoder().encode(splitStrategy)
        container[Columns.splitStrategy] = strategyData
        
        let idsData = try JSONEncoder().encode(participantIds)
        container[Columns.participantIds] = idsData
    }
}
