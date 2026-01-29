//
//  ItineraryView.swift
//  Zengravity
//
//  SwiftUI view displaying the itinerary list.
//

import SwiftUI
import ComposableArchitecture

/// Main view for displaying a trip's itinerary items.
struct ItineraryView: View {
    @Bindable var store: StoreOf<ItineraryFeature>
    
    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading && store.items.isEmpty {
                    loadingView
                } else if store.items.isEmpty {
                    emptyStateView
                } else {
                    itemsList
                }
            }
            .navigationTitle(store.tripTitle)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        store.send(.addButtonTapped)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
                
                ToolbarItem(placement: .automatic) {
                    Button {
                        store.send(.refreshButtonTapped)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(store.isLoading)
                }
            }
            .sheet(item: $store.scope(state: \.addItemSheet, action: \.addItemSheet)) { store in
                AddItemSheet(store: store)
            }
            .alert(
                "Error",
                isPresented: .constant(store.errorMessage != nil)
            ) {
                Button("OK") {
                    // TODO: Clear error
                }
            } message: {
                if let error = store.errorMessage {
                    Text(error)
                }
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
    }
    
    // MARK: - Subviews
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading itinerary...")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Activities", systemImage: "calendar.badge.plus")
        } description: {
            Text("Add your first activity to start planning your trip.")
        } actions: {
            Button {
                store.send(.addButtonTapped)
            } label: {
                Text("Add Activity")
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    private var itemsList: some View {
        List {
            ForEach(groupedByDay, id: \.date) { group in
                Section {
                    ForEach(group.items) { item in
                        ItineraryItemRow(
                            item: item,
                            onTap: { store.send(.itemTapped(item.id)) },
                            onEdit: { store.send(.editButtonTapped(item.id)) },
                            onDelete: { store.send(.deleteButtonTapped(item.id)) }
                        )
                    }
                } header: {
                    Text(group.date, style: .date)
                        .font(.headline)
                        .textCase(nil)
                }
            }
        }
        .listStyle(.inset)
        .refreshable {
            store.send(.refreshButtonTapped)
        }
    }
    
    // MARK: - Grouping
    
    private var groupedByDay: [DayGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: store.items) { item in
            calendar.startOfDay(for: item.startTime)
        }
        return grouped
            .map { DayGroup(date: $0.key, items: $0.value.sorted { $0.startTime < $1.startTime }) }
            .sorted { $0.date < $1.date }
    }
    
    private struct DayGroup: Hashable {
        let date: Date
        let items: [ItineraryItem]
    }
}

// MARK: - Preview

#Preview {
    ItineraryView(
        store: Store(
            initialState: ItineraryFeature.State(
                tripId: UUID(),
                tripTitle: "Japan Adventure",
                items: IdentifiedArray(uniqueElements: [
                    ItineraryItem(
                        tripId: UUID(),
                        startTime: Date(),
                        title: "Arrive at Narita Airport",
                        description: "Flight JL7"
                    ),
                    ItineraryItem(
                        tripId: UUID(),
                        startTime: Date().addingTimeInterval(3600 * 3),
                        title: "Check in at Hotel",
                        description: "Park Hyatt Tokyo"
                    )
                ])
            )
        ) {
            ItineraryFeature()
        } withDependencies: {
            $0.databaseClient = .previewValue
        }
    )
}
