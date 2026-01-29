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
    
    /// Pushes all local dirty records to Supabase using batching and retry logic.
    func pushLocalChanges() async throws {
        // 1. Sync Trips
        let dirtyTrips = try await databaseClient.fetchDirtyTrips()
        if !dirtyTrips.isEmpty {
            try await retry {
                print("🔄 Batch syncing \(dirtyTrips.count) trips...")
                try await supabase.from("trips").upsert(dirtyTrips).execute()
                try await databaseClient.markTripsAsSynced(dirtyTrips.map(\.id))
                print("   ✅ Synced \(dirtyTrips.count) trips")
            }
        }
        
        // 2. Sync Itinerary Items
        let dirtyItems = try await databaseClient.fetchDirtyItineraryItems()
        if !dirtyItems.isEmpty {
            try await retry {
                print("🔄 Batch syncing \(dirtyItems.count) itinerary items...")
                try await supabase.from("itinerary_items").upsert(dirtyItems).execute()
                try await databaseClient.markItineraryItemsAsSynced(dirtyItems.map(\.id))
                print("   ✅ Synced \(dirtyItems.count) itinerary items")
            }
        }
        
        // 3. Sync Expenses
        let dirtyExpenses = try await databaseClient.fetchDirtyExpenses()
        if !dirtyExpenses.isEmpty {
            try await retry {
                print("🔄 Batch syncing \(dirtyExpenses.count) expenses...")
                try await supabase.from("expenses").upsert(dirtyExpenses).execute()
                try await databaseClient.markExpensesAsSynced(dirtyExpenses.map(\.id))
                print("   ✅ Synced \(dirtyExpenses.count) expenses")
            }
        }
    }
    
    /// Pulls remote changes from Supabase and reconciles them with the local database.
    func pullRemoteChanges() async throws {
        try await retry {
            // 1. Pull Trips (Must be first due to FK constraints)
            print("⬇️ Pulling trips...")
            let trips: [Trip] = try await supabase.from("trips").select().execute().value
            try await databaseClient.upsertTrips(trips)
            print("   ✅ Pulled \(trips.count) trips")
            
            // 2. Pull Itinerary Items
            print("⬇️ Pulling itinerary items...")
            let items: [ItineraryItem] = try await supabase.from("itinerary_items").select().execute().value
            try await databaseClient.upsertItineraryItems(items)
            print("   ✅ Pulled \(items.count) itinerary items")
            
            // 3. Pull Expenses
            print("⬇️ Pulling expenses...")
            let expenses: [Expense] = try await supabase.from("expenses").select().execute().value
            try await databaseClient.upsertExpenses(expenses)
            print("   ✅ Pulled \(expenses.count) expenses")
        }
    }
    
    /// Helper for retrying transient network operations.
    private func retry<T>(
        maxAttempts: Int = 3,
        initialDelay: TimeInterval = 1.0,
        operation: () async throws -> T
    ) async throws -> T {
        var lastError: Error?
        for attempt in 1...maxAttempts {
            do {
                return try await operation()
            } catch {
                lastError = error
                // Only retry for network-related errors (simplified check)
                let errorDesc = error.localizedDescription.lowercased()
                let isTransient = errorDesc.contains("connection was lost") || 
                                 errorDesc.contains("timed out") ||
                                 errorDesc.contains("network connection")
                
                if isTransient && attempt < maxAttempts {
                    let delay = initialDelay * pow(2.0, Double(attempt - 1))
                    print("   ⚠️ Attempt \(attempt) failed, retrying in \(String(format: "%.1f", delay))s...")
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                } else {
                    throw error
                }
            }
        }
        throw lastError ?? URLError(.unknown)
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
