//
//  ItineraryFeature.swift
//  Zengravity
//
//  TCA Reducer for managing itinerary items.
//

import ComposableArchitecture
import Foundation

/// Feature for managing a trip's itinerary items.
@Reducer
struct ItineraryFeature {
    // MARK: - State
    
    @ObservableState
    struct State: Equatable {
        var tripId: UUID
        var tripTitle: String
        var items: IdentifiedArrayOf<ItineraryItem> = []
        var isLoading: Bool = false
        var selectedItemId: UUID?
        @Presents var addItemSheet: AddItemFeature.State?
        var errorMessage: String?
    }
    
    // MARK: - Actions
    
    @CasePathable
    enum Action: Equatable {
        case onAppear
        case addButtonTapped
        case itemTapped(UUID)
        case deleteButtonTapped(UUID)
        case editButtonTapped(UUID)
        case refreshButtonTapped
        case itemsLoaded(Result<[ItineraryItem], ZengravityError>)
        case itemSaved(Result<Bool, ZengravityError>)
        case itemDeleted(Result<UUID, ZengravityError>)
        case addItemSheet(PresentationAction<AddItemFeature.Action>)
        case delegate(DelegateAction)
    }
    
    @CasePathable
    enum DelegateAction: Equatable {
        case itemSelected(ItineraryItem)
        case navigateBack
    }
    
    // MARK: - Dependencies
    
    @Dependency(\.databaseClient) var databaseClient
    
    // MARK: - Reducer Body
    
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.isLoading = true
                return .run { [tripId = state.tripId] send in
                    do {
                        let items = try await databaseClient.fetchItineraryItems(tripId)
                        await send(.itemsLoaded(.success(items)))
                    } catch {
                        await send(.itemsLoaded(.failure(ZengravityError(error.localizedDescription))))
                    }
                }
                
            case .addButtonTapped:
                state.addItemSheet = AddItemFeature.State(
                    tripId: state.tripId,
                    mode: .add
                )
                return .none
                
            case .itemTapped(let id):
                state.selectedItemId = id
                if let item = state.items[id: id] {
                    return .send(.delegate(.itemSelected(item)))
                }
                return .none
                
            case .deleteButtonTapped(let id):
                state.items.remove(id: id)
                return .run { send in
                    do {
                        try await databaseClient.deleteItineraryItem(id)
                        await send(.itemDeleted(.success(id)))
                    } catch {
                        await send(.itemDeleted(.failure(ZengravityError(error.localizedDescription))))
                    }
                }
                
            case .editButtonTapped(let id):
                if let item = state.items[id: id] {
                    state.addItemSheet = AddItemFeature.State(
                        tripId: state.tripId,
                        mode: .edit(item)
                    )
                }
                return .none
                
            case .refreshButtonTapped:
                state.isLoading = true
                return .run { [tripId = state.tripId] send in
                    do {
                        let items = try await databaseClient.fetchItineraryItems(tripId)
                        await send(.itemsLoaded(.success(items)))
                    } catch {
                        await send(.itemsLoaded(.failure(ZengravityError(error.localizedDescription))))
                    }
                }
                
            case .itemsLoaded(.success(let items)):
                state.isLoading = false
                state.items = IdentifiedArray(uniqueElements: items)
                state.errorMessage = nil
                return .none
                
            case .itemsLoaded(.failure(let error)):
                state.isLoading = false
                state.errorMessage = error.message
                return .none
                
            case .itemSaved(.success):
                return .none
                
            case .itemSaved(.failure(let error)):
                state.errorMessage = "Failed to save: \(error.message)"
                return .none
                
            case .itemDeleted(.success):
                return .none
                
            case .itemDeleted(.failure(let error)):
                state.errorMessage = "Failed to delete: \(error.message)"
                return .none
                
            case .addItemSheet(.presented(.delegate(.itemSaved(let item)))):
                if let index = state.items.firstIndex(where: { $0.id == item.id }) {
                    state.items[index] = item
                } else {
                    state.items.append(item)
                }
                state.addItemSheet = nil
                return .run { send in
                    do {
                        try await databaseClient.saveItineraryItem(item)
                        await send(.itemSaved(.success(true)))
                    } catch {
                        await send(.itemSaved(.failure(ZengravityError(error.localizedDescription))))
                    }
                }
                
            case .addItemSheet(.presented(.delegate(.cancelled))):
                state.addItemSheet = nil
                return .none
                
            case .addItemSheet:
                return .none
                
            case .delegate:
                return .none
            }
        }
        .ifLet(\.$addItemSheet, action: \.addItemSheet) {
            AddItemFeature()
        }
    }
}
