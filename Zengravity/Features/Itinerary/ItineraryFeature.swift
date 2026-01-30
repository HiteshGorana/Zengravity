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
        /// Pre-computed grouped items by day to avoid expensive recalculation on every render.
        var groupedItems: [DayGroup] = []
        var isLoading: Bool = false
        var selectedItemId: UUID?
        @Presents var addItemSheet: AddItemFeature.State?
        var errorMessage: String?
        
        // Navigation
        var selectedTab: Tab = .itinerary
        var expenses: ExpenseFeature.State
        var vault: VaultFeature.State
        
        init(tripId: UUID, tripTitle: String, items: IdentifiedArrayOf<ItineraryItem> = []) {
            self.tripId = tripId
            self.tripTitle = tripTitle
            self.items = items
            self.groupedItems = Self.groupByDay(Array(items))
            self.expenses = ExpenseFeature.State(tripId: tripId)
            self.vault = VaultFeature.State(tripId: tripId)
        }
        
        /// Groups items by calendar day and sorts them chronologically.
        static func groupByDay(_ items: [ItineraryItem]) -> [DayGroup] {
            let calendar = Calendar.current
            let grouped = Dictionary(grouping: items) { item in
                calendar.startOfDay(for: item.startTime)
            }
            return grouped
                .map { DayGroup(date: $0.key, items: $0.value.sorted { $0.startTime < $1.startTime }) }
                .sorted { $0.date < $1.date }
        }
    }
    
    /// Represents a group of itinerary items for a single day.
    struct DayGroup: Equatable, Hashable, Identifiable {
        var id: Date { date }
        let date: Date
        let items: [ItineraryItem]
    }
    
    enum Tab: String, CaseIterable, Equatable {
        case itinerary = "Itinerary"
        case expenses = "Expenses"
        case vault = "Vault"
    }
    
    // MARK: - Actions
    
    @CasePathable
    enum Action: Equatable {
        case view(ViewAction)
        case `internal`(InternalAction)
        case delegate(DelegateAction)
        case addItemSheet(PresentationAction<AddItemFeature.Action>)
        case expenses(ExpenseFeature.Action)
        case vault(VaultFeature.Action)
    }
    
    @CasePathable
    enum ViewAction: Equatable {
        case onAppear
        case tabChanged(Tab)
        case addButtonTapped
        case itemTapped(UUID)
        case deleteButtonTapped(UUID)
        case editButtonTapped(UUID)
        case refreshButtonTapped
    }
    
    @CasePathable
    enum InternalAction: Equatable {
        case itemsLoaded(Result<[ItineraryItem], ZengravityError>)
        case itemSaved(Result<Bool, ZengravityError>)
        case itemDeleted(Result<UUID, ZengravityError>)
    }
    
    @CasePathable
    enum DelegateAction: Equatable {
        case itemSelected(ItineraryItem)
        case itemSaved // Notify parent that item was saved
        case navigateBack
    }
    
    // MARK: - Dependencies
    
    @Dependency(\.databaseClient) var databaseClient
    
    // MARK: - Reducer Body
    
    var body: some Reducer<State, Action> {
        Scope(state: \.expenses, action: \.expenses) {
            ExpenseFeature()
        }
        
        Scope(state: \.vault, action: \.vault) {
            VaultFeature()
        }
        
        Reduce { state, action in
            switch action {
            case .view(let viewAction):
                switch viewAction {
                case .onAppear:
                    state.isLoading = true
                    return .run { [tripId = state.tripId] send in
                        do {
                            let items = try await databaseClient.fetchItineraryItems(tripId)
                            await send(.internal(.itemsLoaded(.success(items))))
                        } catch {
                            await send(.internal(.itemsLoaded(.failure(ZengravityError(error.localizedDescription)))))
                        }
                    }
                    
                case .tabChanged(let tab):
                    state.selectedTab = tab
                    return .none
                    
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
                    state.groupedItems = State.groupByDay(Array(state.items))
                    return .run { send in
                        do {
                            try await databaseClient.deleteItineraryItem(id)
                            await send(.internal(.itemDeleted(.success(id))))
                        } catch {
                            await send(.internal(.itemDeleted(.failure(ZengravityError(error.localizedDescription)))))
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
                            await send(.internal(.itemsLoaded(.success(items))))
                        } catch {
                            await send(.internal(.itemsLoaded(.failure(ZengravityError(error.localizedDescription)))))
                        }
                    }
                }
                
            case .internal(let internalAction):
                switch internalAction {
                case .itemsLoaded(.success(let items)):
                    state.isLoading = false
                    state.items = IdentifiedArray(uniqueElements: items)
                    state.groupedItems = State.groupByDay(items)
                    state.errorMessage = nil
                    return .none
                    
                case .itemsLoaded(.failure(let error)):
                    state.isLoading = false
                    state.errorMessage = error.message
                    return .none
                    
                case .itemSaved(.success):
                    // When sync triggers save success if we tracked it, but here adding item sheet handles it.
                    // This case might be unused if add sheet handles saving? 
                    // Wait, previous code had .itemSaved. Let's keep it.
                    return .none
                    
                case .itemSaved(.failure(let error)):
                    state.errorMessage = "Failed to save: \(error.message)"
                    return .none
                    
                case .itemDeleted(.success):
                    return .none
                    
                case .itemDeleted(.failure(let error)):
                    state.errorMessage = "Failed to delete: \(error.message)"
                    return .none
                }
                
            case .addItemSheet(.presented(.delegate(.itemSaved(let item)))):
                if let index = state.items.firstIndex(where: { $0.id == item.id }) {
                    state.items[index] = item
                } else {
                    state.items.append(item)
                }
                state.groupedItems = State.groupByDay(Array(state.items))
                state.addItemSheet = nil
                return .run { send in
                    do {
                        try await databaseClient.saveItineraryItem(item)
                        await send(.internal(.itemSaved(.success(true))))
                        await send(.delegate(.itemSaved)) // Notify parent
                    } catch {
                        await send(.internal(.itemSaved(.failure(ZengravityError(error.localizedDescription)))))
                    }
                }
                
            case .addItemSheet(.presented(.delegate(.cancelled))):
                state.addItemSheet = nil
                return .none
                
            case .addItemSheet:
                return .none
                
            case .expenses:
                return .none
                
            case .vault:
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
