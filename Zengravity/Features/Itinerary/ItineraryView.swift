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
            VStack(spacing: 0) {
                Picker("Tab", selection: $store.selectedTab.sending(\.view.tabChanged)) {
                    ForEach(ItineraryFeature.Tab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                switch store.selectedTab {
                case .itinerary:
                    itineraryContent
                case .expenses:
                    ExpenseView(store: store.scope(state: \.expenses, action: \.expenses))
                case .vault:
                    VaultView(store: store.scope(state: \.vault, action: \.vault))
                }
            }
            .navigationTitle(store.tripTitle)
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
            store.send(.view(.onAppear))
        }
        .zgBackground()
    }
    
    // MARK: - Subviews
    
    private var itineraryContent: some View {
        Group {
            if store.isLoading && store.items.isEmpty {
                loadingView
            } else if store.items.isEmpty {
                emptyStateView
            } else {
                itemsList
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    store.send(.view(.addButtonTapped))
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
            
            ToolbarItem(placement: .automatic) {
                Button {
                    store.send(.view(.refreshButtonTapped))
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(store.isLoading)
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            .scaleEffect(1.5)
            Text("Loading itinerary...")
                .font(ZGFont.body)
                .foregroundStyle(Color.zgTextSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.zgBackground)
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Activities", systemImage: "calendar.badge.plus")
                .foregroundStyle(Color.zgAccent)
        } description: {
            Text("Add your first activity to start planning your trip.")
                .font(ZGFont.body)
                .foregroundStyle(Color.zgTextSecondary)
        } actions: {
            Button {
                store.send(.view(.addButtonTapped))
            } label: {
                Text("Add Activity")
                    .font(ZGFont.headline)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.zgAccent)
        }
        .background(Color.zgBackground)
    }
    
    private var itemsList: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                ForEach(groupedByDay, id: \.date) { group in
                    Section {
                        ForEach(group.items) { item in
                            ItineraryItemRow(
                                item: item,
                                onTap: { store.send(.view(.itemTapped(item.id))) },
                                onEdit: { store.send(.view(.editButtonTapped(item.id))) },
                                onDelete: { store.send(.view(.deleteButtonTapped(item.id))) }
                            )
                            .padding(.horizontal, 16)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    } header: {
                        dateHeader(for: group.date)
                    }
                }
            }
            .padding(.bottom, 40)
        }
        .scrollContentBackground(.hidden)
        .background(Color.zgBackground)
        .refreshable {
            store.send(.view(.refreshButtonTapped))
        }
        .animation(Motion.smooth, value: store.items)
    }
    
    private func dateHeader(for date: Date) -> some View {
        HStack {
            Text(date, style: .date)
                .font(ZGFont.title2)
                .foregroundStyle(Color.zgAccent)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.zgBackground.opacity(0.95))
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
