//
//  DatabaseClient.swift
//  Zengravity
//
//  TCA-compatible dependency client for database operations.
//

import Foundation
import Dependencies
import DependenciesMacros

/// A dependency client for all database operations.
///
/// Following TCA best practices:
/// - UI components NEVER read from the DB directly
/// - All database access goes through this client
/// - Provides `liveValue` for production and `previewValue` for SwiftUI previews
@DependencyClient
struct DatabaseClient: Sendable {
    // MARK: - Trip Operations
    
    var fetchTrips: @Sendable () async throws -> [Trip] = { [] }
    var saveTrip: @Sendable (Trip) async throws -> Void
    var deleteTrip: @Sendable (UUID) async throws -> Void
    var fetchDirtyTrips: @Sendable () async throws -> [Trip] = { [] }
    var markTripAsSynced: @Sendable (UUID) async throws -> Void
    var markTripsAsSynced: @Sendable ([UUID]) async throws -> Void
    var upsertTrips: @Sendable ([Trip]) async throws -> Void
    
    // MARK: - Itinerary Item Operations
    
    var fetchItineraryItems: @Sendable (UUID) async throws -> [ItineraryItem] = { _ in [] }
    var saveItineraryItem: @Sendable (ItineraryItem) async throws -> Void
    var deleteItineraryItem: @Sendable (UUID) async throws -> Void
    var fetchDirtyItineraryItems: @Sendable () async throws -> [ItineraryItem] = { [] }
    var markItineraryItemAsSynced: @Sendable (UUID) async throws -> Void
    var markItineraryItemsAsSynced: @Sendable ([UUID]) async throws -> Void
    var upsertItineraryItems: @Sendable ([ItineraryItem]) async throws -> Void
    
    // MARK: - Trip Member Operations
    
    var fetchTripMembers: @Sendable (UUID) async throws -> [TripMember] = { _ in [] }
    var saveTripMember: @Sendable (TripMember) async throws -> Void
    var deleteTripMember: @Sendable (UUID) async throws -> Void
    
    // MARK: - Expense Operations
    
    var fetchExpenses: @Sendable (UUID) async throws -> [Expense] = { _ in [] }
    var saveExpense: @Sendable (Expense) async throws -> Void
    var deleteExpense: @Sendable (UUID) async throws -> Void
    var totalExpenses: @Sendable (UUID) async throws -> Decimal = { _ in .zero }
    var fetchDirtyExpenses: @Sendable () async throws -> [Expense] = { [] }
    var markExpenseAsSynced: @Sendable (UUID) async throws -> Void
    var markExpensesAsSynced: @Sendable ([UUID]) async throws -> Void
    var upsertExpenses: @Sendable ([Expense]) async throws -> Void
}


// MARK: - Dependency Key

extension DatabaseClient: DependencyKey {
    /// Live implementation connecting to real GRDB instance
    static var liveValue: DatabaseClient {
        let database = AppDatabase.shared
        
        return DatabaseClient(
            fetchTrips: { try await database.fetchAllTrips() },
            saveTrip: { try await database.saveTrip($0) },
            deleteTrip: { try await database.deleteTrip(id: $0) },
            fetchDirtyTrips: { try await database.fetchDirtyTrips() },
            markTripAsSynced: { try await database.markTripAsSynced(id: $0) },
            markTripsAsSynced: { try await database.markTripsAsSynced(ids: $0) },
            upsertTrips: { try await database.upsertTrips($0) },
            fetchItineraryItems: { try await database.fetchItineraryItems(tripId: $0) },
            saveItineraryItem: { try await database.saveItineraryItem($0) },
            deleteItineraryItem: { try await database.deleteItineraryItem(id: $0) },
            fetchDirtyItineraryItems: { try await database.fetchDirtyItineraryItems() },
            markItineraryItemAsSynced: { try await database.markItineraryItemAsSynced(id: $0) },
            markItineraryItemsAsSynced: { try await database.markItineraryItemsAsSynced(ids: $0) },

            upsertItineraryItems: { try await database.upsertItineraryItems($0) },
            fetchTripMembers: { try await database.fetchTripMembers(tripId: $0) },
            saveTripMember: { try await database.saveTripMember($0) },
            deleteTripMember: { try await database.deleteTripMember(id: $0) },
            fetchExpenses: { try await database.fetchExpenses(tripId: $0) },
            saveExpense: { try await database.saveExpense($0) },
            deleteExpense: { try await database.deleteExpense(id: $0) },
            totalExpenses: { try await database.totalExpenses(tripId: $0) },
            fetchDirtyExpenses: { try await database.fetchDirtyExpenses() },
            markExpenseAsSynced: { try await database.markExpenseAsSynced(id: $0) },
            markExpensesAsSynced: { try await database.markExpensesAsSynced(ids: $0) },
            upsertExpenses: { try await database.upsertExpenses($0) }
        )

    }
    
    /// Preview implementation with in-memory mock data
    static var previewValue: DatabaseClient {
        let mockTrips: [Trip] = [
            Trip(title: "Japan Adventure 2026"),
            Trip(title: "Europe Road Trip"),
            Trip(title: "Weekend in Goa")
        ]
        
        let mockItems: [ItineraryItem] = [
            ItineraryItem(
                tripId: mockTrips[0].id,
                startTime: Date(),
                title: "Arrive at Narita Airport",
                description: "Flight JL7, Terminal 2"
            ),
            ItineraryItem(
                tripId: mockTrips[0].id,
                startTime: Date().addingTimeInterval(3600 * 3),
                title: "Check in at Hotel",
                description: "Park Hyatt Tokyo"
            ),
            ItineraryItem(
                tripId: mockTrips[0].id,
                startTime: Date().addingTimeInterval(3600 * 6),
                title: "Dinner at Sushi Dai",
                description: "Tsukiji Fish Market"
            )
        ]
        
        return DatabaseClient(
            fetchTrips: { mockTrips },
            saveTrip: { _ in },
            deleteTrip: { _ in },
            fetchDirtyTrips: { [] },
            markTripAsSynced: { _ in },
            markTripsAsSynced: { _ in },
            upsertTrips: { _ in },
            fetchItineraryItems: { tripId in
                mockItems.filter { $0.tripId == tripId }
            },
            saveItineraryItem: { _ in },
            deleteItineraryItem: { _ in },
            fetchDirtyItineraryItems: { [] },
            markItineraryItemAsSynced: { _ in },
            markItineraryItemsAsSynced: { _ in },
            upsertItineraryItems: { _ in },
            fetchTripMembers: { _ in [] },
            saveTripMember: { _ in },
            deleteTripMember: { _ in },
            fetchExpenses: { _ in [] },
            saveExpense: { _ in },
            deleteExpense: { _ in },

            totalExpenses: { _ in Decimal(150.50) },
            fetchDirtyExpenses: { [] },
            markExpenseAsSynced: { _ in },
            markExpensesAsSynced: { _ in },
            upsertExpenses: { _ in }
        )

    }
    
    /// Test implementation that fails for unimplemented operations
    static var testValue: DatabaseClient {
        DatabaseClient()
    }
}

// MARK: - Dependency Values Extension

extension DependencyValues {
    var databaseClient: DatabaseClient {
        get { self[DatabaseClient.self] }
        set { self[DatabaseClient.self] = newValue }
    }
}
