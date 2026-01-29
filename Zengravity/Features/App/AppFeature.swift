//
//  AppFeature.swift
//  Zengravity
//
//  Root TCA Reducer composing all child features.
//

import ComposableArchitecture
import Foundation
import Supabase


/// Root feature composing all child features with navigation.
@Reducer
struct AppFeature {
    // MARK: - State
    
    @ObservableState
    struct State: Equatable {
        var trips: IdentifiedArrayOf<Trip> = []
        var isLoading: Bool = false
        var errorMessage: String?
        @Presents var selectedTrip: ItineraryFeature.State?
        var isShowingAddSheet: Bool = false
        var newTripTitle: String = ""
        var isSyncing: Bool = false
        var isLocked: Bool = true // Default to locked
    }

    
    // MARK: - Actions
    
    @CasePathable
    enum Action: BindableAction, Equatable {
        case binding(BindingAction<State>)
        case onAppear
        case tripTapped(UUID)
        case addTripButtonTapped
        case deleteTripTapped(UUID)
        case addSheetConfirmTapped
        case addSheetCancelTapped
        case tripsLoaded(Result<[Trip], ZengravityError>)
        case tripSaved(Result<Trip, ZengravityError>)
        case tripDeleted(Result<UUID, ZengravityError>)
        case selectedTrip(PresentationAction<ItineraryFeature.Action>)
        case syncData
        case unlockApp
        case checkBiometrics
    }
    
    // MARK: - Dependencies
    
    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.syncService) var syncService
    var biometricService = BiometricService()

    
    // MARK: - Reducer Body
    
    var body: some ReducerOf<Self> {
        BindingReducer()
        
        Reduce { state, action in
            switch action {
            case .binding:
                return .none
                
            case .onAppear:
                state.isLoading = true
                return .merge(
                    .send(.checkBiometrics),
                    .run { send in
                        await send(.syncData)
                        do {
                            let trips = try await databaseClient.fetchTrips()
                            await send(.tripsLoaded(.success(trips)))
                        } catch {
                            await send(.tripsLoaded(.failure(ZengravityError(error.localizedDescription))))
                        }
                    }
                )

                
            case .tripTapped(let id):
                if let trip = state.trips[id: id] {
                    state.selectedTrip = ItineraryFeature.State(
                        tripId: trip.id,
                        tripTitle: trip.title
                    )
                }
                return .none
                
            case .addTripButtonTapped:
                state.newTripTitle = ""
                state.isShowingAddSheet = true
                return .none
                
            case .deleteTripTapped(let id):
                state.trips.remove(id: id)
                return .run { send in
                    do {
                        try await databaseClient.deleteTrip(id)
                        await send(.tripDeleted(.success(id)))
                    } catch {
                        await send(.tripDeleted(.failure(ZengravityError(error.localizedDescription))))
                    }
                }
                
            case .addSheetConfirmTapped:
                let title = state.newTripTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                state.isShowingAddSheet = false
                guard !title.isEmpty else { return .none }
                
                let trip = Trip(title: title)
                state.trips.insert(trip, at: 0)
                return .run { send in
                    do {
                        try await databaseClient.saveTrip(trip)
                        await send(.tripSaved(.success(trip)))
                    } catch {
                        await send(.tripSaved(.failure(ZengravityError(error.localizedDescription))))
                    }
                }
                
            case .addSheetCancelTapped:
                state.isShowingAddSheet = false
                return .none
                
            case .tripsLoaded(.success(let trips)):
                state.isLoading = false
                state.trips = IdentifiedArray(uniqueElements: trips)
                state.errorMessage = nil
                
                // If a trip is currently selected, refresh its items
                if state.selectedTrip != nil {
                     return .send(.selectedTrip(.presented(.refreshButtonTapped)))
                }
                
                return .none
                
            case .tripsLoaded(.failure(let error)):
                state.isLoading = false
                state.errorMessage = error.message
                return .none
                
            case .tripSaved(.success):
                return .send(.syncData)

                
            case .tripSaved(.failure(let error)):
                state.errorMessage = "Failed to save trip: \(error.message)"
                return .none
                
            case .tripDeleted(.success):
                return .none
                
            case .tripDeleted(.failure(let error)):
                state.errorMessage = "Failed to delete: \(error.message)"
                return .none
                
            case .selectedTrip(.presented(.delegate(.navigateBack))):
                state.selectedTrip = nil
                return .none
                
            case .selectedTrip(.presented(.itemSaved(.success))):
                return .send(.syncData)
                
            case .selectedTrip:
                return .none

                
            case .syncData:
                guard !state.isSyncing else { return .none }
                state.isSyncing = true
                return .run { send in
                    do {
                        try await syncService.pushLocalChanges()
                        try await syncService.pullRemoteChanges()
                        
                        // Refresh UI with latest data
                        let trips = try await databaseClient.fetchTrips()
                        await send(.tripsLoaded(.success(trips)))
                        
                    } catch {
                        // Use a more robust logging format to avoid console render issues
                        if let pgError = error as? PostgrestError {
                            print("Sync failed (Postgrest): \(pgError.message) - \(pgError.detail ?? "no detail")")
                        } else {
                            print("Sync failed: \(error.localizedDescription)")
                        }
                    }

                    await send(.binding(.set(\.isSyncing, false)))
                }

            case .checkBiometrics:
                return .run { [biometricService] send in
                    let success = await biometricService.authenticateUser()
                    if success {
                        await send(.unlockApp)
                    }
                }
                
            case .unlockApp:
                state.isLocked = false
                return .none
            }

        }

        .ifLet(\.$selectedTrip, action: \.selectedTrip) {
            ItineraryFeature()
        }
    }
}
