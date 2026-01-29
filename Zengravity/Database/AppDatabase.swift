//
//  AppDatabase.swift
//  Zengravity
//

import Foundation
import GRDB

/// Manages the SQLite database connection and migrations.
final class AppDatabase: Sendable {
    private let dbQueue: DatabaseQueue
    
    static let shared = try! AppDatabase(inMemory: false)
    
    init(inMemory: Bool = false) throws {
        if inMemory {
            dbQueue = try DatabaseQueue()
        } else {
            let fileManager = FileManager.default
            let appSupportURL = try fileManager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let directoryURL = appSupportURL.appendingPathComponent("Zengravity", isDirectory: true)
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            
            let databaseURL = directoryURL.appendingPathComponent("zengravity.sqlite")
            
            var config = Configuration()
            config.prepareDatabase { db in
                try db.execute(sql: "PRAGMA journal_mode = WAL")
                try db.execute(sql: "PRAGMA synchronous = NORMAL")
            }
            
            dbQueue = try DatabaseQueue(path: databaseURL.path, configuration: config)
        }
        
        try migrator.migrate(dbQueue)
    }
    
    private var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()
        #if DEBUG
        migrator.eraseDatabaseOnSchemaChange = true
        #endif
        
        migrator.registerMigration("v1_create_tables") { db in
            try db.create(table: "trips") { t in
                t.primaryKey("id", .text)
                t.column("title", .text).notNull()
                t.column("invite_code", .text).notNull().unique()
                t.column("created_at", .datetime).notNull()
                t.column("updated_at", .datetime).notNull()
                t.column("dirty_flag", .boolean).notNull().defaults(to: true)
            }
            
            try db.create(table: "itinerary_items") { t in
                t.primaryKey("id", .text)
                t.column("trip_id", .text).notNull().references("trips", onDelete: .cascade)
                t.column("start_time", .datetime).notNull()
                t.column("title", .text).notNull()
                t.column("description", .text).notNull().defaults(to: "")
                t.column("location_lat", .double)
                t.column("location_lng", .double)
                t.column("last_modified_by", .text)
                t.column("updated_at", .datetime).notNull()
                t.column("dirty_flag", .boolean).notNull().defaults(to: true)
            }
            
            try db.create(table: "expenses") { t in
                t.primaryKey("id", .text)
                t.column("trip_id", .text).notNull().references("trips", onDelete: .cascade)
                t.column("amount", .text).notNull()
                t.column("payer_id", .text).notNull()
                t.column("currency_code", .text).notNull().defaults(to: "USD")
                t.column("description", .text).notNull().defaults(to: "")
                t.column("created_at", .datetime).notNull()
                t.column("updated_at", .datetime).notNull()
                t.column("dirty_flag", .boolean).notNull().defaults(to: true)
            }
        }
        
        migrator.registerMigration("v2_add_deleted_at") { db in
            try db.alter(table: "trips") { t in
                t.add(column: "deleted_at", .datetime)
            }
            try db.alter(table: "itinerary_items") { t in
                t.add(column: "deleted_at", .datetime)
            }
            try db.alter(table: "expenses") { t in
                t.add(column: "deleted_at", .datetime)
            }
        }
        
        migrator.registerMigration("v3_add_trip_members") { db in
            try db.create(table: "trip_members") { t in
                t.primaryKey("id", .text)
                t.column("trip_id", .text).notNull().references("trips", onDelete: .cascade)
                t.column("name", .text).notNull()
                t.column("isCurrentUser", .boolean).notNull().defaults(to: false)
                t.column("updated_at", .datetime).notNull()
            }
        }

        
        return migrator
    }
}

extension AppDatabase {
    func read<T>(_ value: @escaping @Sendable (Database) throws -> T) async throws -> T {
        try await dbQueue.read(value)
    }
    
    func write<T>(_ updates: @escaping @Sendable (Database) throws -> T) async throws -> T {
        try await dbQueue.write(updates)
    }
}

extension AppDatabase {
    func fetchAllTrips() async throws -> [Trip] {
        try await read { db in
            try Trip.filter(Trip.Columns.deletedAt == nil)
                .order(Trip.Columns.createdAt.desc)
                .fetchAll(db)
        }
    }
    
    func saveTrip(_ trip: Trip) async throws {
        try await write { db in
            try trip.save(db)
        }
    }
    
    func deleteTrip(id: UUID) async throws {
        try await write { db in
            if var trip = try Trip.fetchOne(db, id: id) {
                trip.deletedAt = Date()
                trip.dirtyFlag = true
                try trip.update(db)
                
                // Also soft-delete cascade to items and expenses?
                // For now, simpler to just soft-delete the parent, or we can cascadingly update children.
                // Given we filter by tripId, deleting the trip implicitly hides children,
                // but for sync correctness, children should probably stay as is until the parent deletion syncs?
                // Actually, if we soft-delete the parent, queries for children usually filter by tripId.
                // Let's stick to soft-deleting the Trip.
            }
        }
    }
    
    func fetchDirtyTrips() async throws -> [Trip] {
        try await read { db in
            try Trip.filter(Trip.Columns.dirtyFlag == true).fetchAll(db)
        }
    }
    
    func markTripAsSynced(id: UUID) async throws {
        try await write { db in
            if var trip = try Trip.fetchOne(db, id: id) {
                trip.dirtyFlag = false
                try trip.update(db)
            }
        }
    }
    
    func markTripsAsSynced(ids: [UUID]) async throws {
        try await write { db in
            try Trip.filter(ids.contains(Trip.Columns.id))
                .updateAll(db, Trip.Columns.dirtyFlag.set(to: false))
        }
    }
    
    func upsertTrips(_ trips: [Trip]) async throws {
        try await write { db in
            for remoteTrip in trips {
                if let localTrip = try Trip.fetchOne(db, id: remoteTrip.id) {
                    // Update if remote is newer OR if remote is deleted (deleted usually wins)
                    // But standard logic: check timestamp.
                    if remoteTrip.updatedAt > localTrip.updatedAt {
                        var toSave = remoteTrip
                        toSave.dirtyFlag = false 
                        try toSave.save(db)
                    }
                } else {
                    // Start fresh
                    var toSave = remoteTrip
                    toSave.dirtyFlag = false
                    try toSave.save(db)
                }
            }
        }
    }
}


extension AppDatabase {
    func fetchItineraryItems(tripId: UUID) async throws -> [ItineraryItem] {
        try await read { db in
            try ItineraryItem
                .filter(ItineraryItem.Columns.tripId == tripId)
                .filter(ItineraryItem.Columns.deletedAt == nil)
                .order(ItineraryItem.Columns.startTime)
                .fetchAll(db)
        }
    }
    
    func saveItineraryItem(_ item: ItineraryItem) async throws {
        try await write { db in
            try item.save(db)
        }
    }
    
    func deleteItineraryItem(id: UUID) async throws {
        try await write { db in
            if var item = try ItineraryItem.fetchOne(db, id: id) {
                item.deletedAt = Date()
                item.dirtyFlag = true
                try item.update(db)
            }
        }
    }
    
    func fetchDirtyItineraryItems() async throws -> [ItineraryItem] {
        try await read { db in
            try ItineraryItem
                .filter(ItineraryItem.Columns.dirtyFlag == true)
                .fetchAll(db)
        }
    }
    
    func markItineraryItemAsSynced(id: UUID) async throws {
        try await write { db in
            if var item = try ItineraryItem.fetchOne(db, id: id) {
                item.dirtyFlag = false
                try item.update(db)
            }
        }
    }
    
    func markItineraryItemsAsSynced(ids: [UUID]) async throws {
        try await write { db in
            try ItineraryItem.filter(ids.contains(ItineraryItem.Columns.id))
                .updateAll(db, ItineraryItem.Columns.dirtyFlag.set(to: false))
        }
    }
    
    func upsertItineraryItems(_ items: [ItineraryItem]) async throws {
        try await write { db in
            for remoteItem in items {
                if let localItem = try ItineraryItem.fetchOne(db, id: remoteItem.id) {
                    if remoteItem.updatedAt > localItem.updatedAt {
                        var toSave = remoteItem
                        toSave.dirtyFlag = false
                        try toSave.save(db)
                    }
                } else {
                    var toSave = remoteItem
                    toSave.dirtyFlag = false
                    try toSave.save(db)
                }
            }
        }
    }
}


extension AppDatabase {
    func fetchExpenses(tripId: UUID) async throws -> [Expense] {
        try await read { db in
            try Expense
                .filter(Expense.Columns.tripId == tripId)
                .filter(Expense.Columns.deletedAt == nil)
                .order(Expense.Columns.createdAt.desc)
                .fetchAll(db)
        }
    }
    
    func saveExpense(_ expense: Expense) async throws {
        try await write { db in
            try expense.save(db)
        }
    }
    
    func deleteExpense(id: UUID) async throws {
        try await write { db in
            if var expense = try Expense.fetchOne(db, id: id) {
                expense.deletedAt = Date()
                expense.dirtyFlag = true
                try expense.update(db)
            }
        }
    }
    
    func fetchDirtyExpenses() async throws -> [Expense] {
        try await read { db in
            try Expense.filter(Expense.Columns.dirtyFlag == true).fetchAll(db)
        }
    }
    
    func markExpenseAsSynced(id: UUID) async throws {
        try await write { db in
            if var expense = try Expense.fetchOne(db, id: id) {
                expense.dirtyFlag = false
                try expense.update(db)
            }
        }
    }
    
    func markExpensesAsSynced(ids: [UUID]) async throws {
        try await write { db in
            try Expense.filter(ids.contains(Expense.Columns.id))
                .updateAll(db, Expense.Columns.dirtyFlag.set(to: false))
        }
    }
    
    func upsertExpenses(_ expenses: [Expense]) async throws {
        try await write { db in
            for remoteExpense in expenses {
                if let localExpense = try Expense.fetchOne(db, id: remoteExpense.id) {
                    if remoteExpense.updatedAt > localExpense.updatedAt {
                        var toSave = remoteExpense
                        toSave.dirtyFlag = false
                        try toSave.save(db)
                    }
                } else {
                    var toSave = remoteExpense
                    toSave.dirtyFlag = false
                    try toSave.save(db)
                }
            }
        }
    }
    
    func totalExpenses(tripId: UUID) async throws -> Decimal {

        try await read { db in
            let amounts = try Decimal.fetchAll(db, Expense
                .filter(Expense.Columns.tripId == tripId)
                .select(Expense.Columns.amount))
            return amounts.reduce(Decimal(0), +)
        }
    }
}


// MARK: - AppDatabase Extension for Members

extension AppDatabase {
    func fetchTripMembers(tripId: UUID) async throws -> [TripMember] {
        try await read { db in
            try TripMember
                .filter(TripMember.Columns.tripId == tripId)
                .fetchAll(db)
        }
    }
    
    func saveTripMember(_ member: TripMember) async throws {
        try await write { db in
            try member.save(db)
        }
    }
    
    func deleteTripMember(id: UUID) async throws {
        try await write { db in
            try TripMember.deleteOne(db, id: id)
        }
    }
}

