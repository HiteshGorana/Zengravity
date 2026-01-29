//
//  SyncService.swift
//  Zengravity
//

import Foundation
import ComposableArchitecture
import Supabase

/// A service responsible for synchronizing local data with Supabase.
actor SyncService {
    @Dependency(\.databaseClient) var databaseClient
    
    /// Pushes all local dirty records to Supabase.
    func pushLocalChanges() async throws {
        // 1. Sync Trips
        let dirtyTrips = try await databaseClient.fetchDirtyTrips()
        for trip in dirtyTrips {
            try await supabase.from("trips").upsert(trip).execute()
            try await databaseClient.markTripAsSynced(trip.id)
        }
        
        // 2. Sync Itinerary Items
        let dirtyItems = try await databaseClient.fetchDirtyItineraryItems()
        for item in dirtyItems {
            try await supabase.from("itinerary_items").upsert(item).execute()
            try await databaseClient.markItineraryItemAsSynced(item.id)
        }
        
        // 3. Sync Expenses
        let dirtyExpenses = try await databaseClient.fetchDirtyExpenses()
        for expense in dirtyExpenses {
            try await supabase.from("expenses").upsert(expense).execute()
            try await databaseClient.markExpenseAsSynced(expense.id)
        }
    }
    
    /// Periodically pulls updates from Supabase (Simple implementation).
    func pullRemoteChanges() async throws {
        // TODO: Implement pull logic with updatedAt filters
    }
}

// MARK: - Dependency Key

extension SyncService: DependencyKey {
    static let liveValue = SyncService()
}

extension DependencyValues {
    var syncService: SyncService {
        get { self[SyncService.self] }
        set { self[SyncService.self] = newValue }
    }
}
