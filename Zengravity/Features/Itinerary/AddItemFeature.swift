//
//  AddItemFeature.swift
//  Zengravity
//
//  TCA Reducer for adding/editing itinerary items.
//

import ComposableArchitecture
import Foundation

/// Feature for adding or editing itinerary items.
@Reducer
struct AddItemFeature {
    // MARK: - State
    
    @ObservableState
    struct State: Equatable {
        var tripId: UUID
        var mode: Mode
        var title: String = ""
        var description: String = ""
        var startTime: Date = Date()
        var locationLat: String = ""
        var locationLng: String = ""
        
        var isValid: Bool {
            !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        
        var navigationTitle: String {
            switch mode {
            case .add: return "Add Activity"
            case .edit: return "Edit Activity"
            }
        }
        
        enum Mode: Equatable {
            case add
            case edit(ItineraryItem)
        }
        
        init(tripId: UUID, mode: Mode) {
            self.tripId = tripId
            self.mode = mode
            
            // Pre-fill for edit mode
            if case .edit(let item) = mode {
                self.title = item.title
                self.description = item.description
                self.startTime = item.startTime
                if let lat = item.locationLat {
                    self.locationLat = String(lat)
                }
                if let lng = item.locationLng {
                    self.locationLng = String(lng)
                }
            }
        }
    }
    
    // MARK: - Actions
    
    @CasePathable
    enum Action: BindableAction, Equatable {
        case binding(BindingAction<State>)
        case saveButtonTapped
        case cancelButtonTapped
        case delegate(DelegateAction)
    }
    
    @CasePathable
    enum DelegateAction: Equatable {
        case itemSaved(ItineraryItem)
        case cancelled
    }
    
    // MARK: - Reducer Body
    
    var body: some Reducer<State, Action> {
        BindingReducer()
        
        Reduce { state, action in
            switch action {
            case .binding:
                return .none
                
            case .saveButtonTapped:
                let item: ItineraryItem
                
                switch state.mode {
                case .add:
                    item = ItineraryItem(
                        tripId: state.tripId,
                        startTime: state.startTime,
                        title: state.title.trimmingCharacters(in: .whitespacesAndNewlines),
                        description: state.description,
                        locationLat: Double(state.locationLat),
                        locationLng: Double(state.locationLng)
                    )
                case .edit(var existingItem):
                    existingItem.title = state.title.trimmingCharacters(in: .whitespacesAndNewlines)
                    existingItem.description = state.description
                    existingItem.startTime = state.startTime
                    existingItem.locationLat = Double(state.locationLat)
                    existingItem.locationLng = Double(state.locationLng)
                    item = existingItem.withUpdatedTimestamp()
                }
                
                return .send(.delegate(.itemSaved(item)))
                
            case .cancelButtonTapped:
                return .send(.delegate(.cancelled))
                
            case .delegate:
                return .none
            }
        }
    }
}
