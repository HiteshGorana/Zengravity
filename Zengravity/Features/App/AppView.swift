//
//  AppView.swift
//  Zengravity
//
//  Root view displaying the list of trips.
//

import SwiftUI
import ComposableArchitecture

/// Root view displaying all trips with navigation to itineraries.
struct AppView: View {
    @Bindable var store: StoreOf<AppFeature>
    
    var body: some View {
        NavigationSplitView {
            Group {
                if store.isLoading && store.trips.isEmpty {
                    loadingView
                } else if store.trips.isEmpty {
                    emptyStateView
                } else {
                    tripsList
                }
            }
            .navigationTitle("My Trips")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 12) {
                        Button {
                            store.send(.view(.syncButtonTapped))
                        } label: {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .rotationEffect(.degrees(store.isSyncing ? 360 : 0))
                                .animation(store.isSyncing ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: store.isSyncing)
                        }
                        .disabled(store.isSyncing)
                        .help("Sync data with Supabase")

                        Button {
                            store.send(.view(.addTripButtonTapped))
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }

            }
        } detail: {
            if let tripStore = store.scope(state: \.selectedTrip, action: \.selectedTrip.presented) {
                ItineraryView(store: tripStore)
                    .id(tripStore.state.tripId)
            } else {


                ContentUnavailableView(
                    "Select a Trip",
                    systemImage: "airplane.departure",
                    description: Text("Choose a trip from the sidebar to view its itinerary.")
                )
            }
        }
        .onAppear {
            store.send(.view(.onAppear))
        }

        .zgBackground() // Apply global void black background
        .overlay {
            if store.isLocked {
                ZStack {
                    Rectangle()
                        .fill(Color.zgBackground)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(Color.zgAccent)
                        
                        Text("Zengravity Locked")
                            .font(ZGFont.title)
                            .foregroundStyle(Color.zgTextPrimary)
                        
                        Button("Unlock") {
                            store.send(.view(.checkBiometrics))
                        }
                        .font(ZGFont.headline)
                        .buttonStyle(.borderedProminent)
                        .tint(Color.zgAccent)
                    }
                }
                .transition(.opacity.animation(Motion.snappy))
                .zIndex(100)
            }
        }
        .sheet(isPresented: $store.isShowingAddSheet) {
            AddTripSheet(store: store)
        }
    }
    
    // MARK: - Subviews
    
    // MARK: - Subviews
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading trips...")
                .font(ZGFont.body)
                .foregroundStyle(Color.zgTextSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.zgBackground)
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Trips", systemImage: "airplane")
                .foregroundStyle(Color.zgAccent)
        } description: {
            Text("Create your first trip to start planning your next adventure.")
                .font(ZGFont.body)
                .foregroundStyle(Color.zgTextSecondary)
        } actions: {
            Button {
                store.send(.view(.addTripButtonTapped))
            } label: {
                Text("Create Trip")
                    .font(ZGFont.headline)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.zgAccent)
        }
        .background(Color.zgBackground)
    }
    
    private var tripsList: some View {
        List(selection: Binding(
            get: { store.selectedTrip?.tripId },
            set: { id in
                if let id {
                    store.send(.view(.tripTapped(id)))
                }
            }
        )) {
            ForEach(store.trips) { trip in
                TripRow(trip: trip)
                    .tag(trip.id)
                    .listRowBackground(Color.clear) // Ensure glass card stands out
                    .listRowSeparator(.hidden)
                    .contextMenu {
                        Button(role: .destructive) {
                            store.send(.view(.deleteTripTapped(trip.id)))
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            store.send(.view(.deleteTripTapped(trip.id)))
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden) // Allow custom background to show
        .background(Color.zgBackground)
    }
}

// MARK: - Add Trip Sheet

struct AddTripSheet: View {
    @Bindable var store: StoreOf<AppFeature>
    @FocusState private var isTitleFocused: Bool
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Trip name", text: $store.newTripTitle)
                        .focused($isTitleFocused)
#if os(iOS)
                        .textInputAutocapitalization(.words)
#endif

                } header: {
                    Text("Create a new trip")
                }
            }
            .formStyle(.grouped)
            .navigationTitle("New Trip")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        store.send(.view(.addSheetCancelTapped))
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        store.send(.view(.addSheetConfirmTapped))
                    }
                    .disabled(store.newTripTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .fontWeight(.semibold)
                    .tint(Color.zgAccent)
                }
            }
            .onAppear {
                isTitleFocused = true
            }
        }
        .frame(minWidth: 300, minHeight: 200)
    }
}

// MARK: - Trip Row

struct TripRow: View {
    let trip: Trip
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(trip.title)
                .font(ZGFont.title3)
                .foregroundStyle(Color.zgTextPrimary)
            
            HStack(spacing: 8) {
                Label(trip.inviteCode.uppercased(), systemImage: "ticket.fill")
                    .font(ZGFont.caption)
                    .foregroundStyle(Color.zgAccent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.zgAccent.opacity(0.1))
                    .clipShape(Capsule())
                
                Spacer()
                
                Text(trip.createdAt, formatter: dateFormatter)
                    .font(ZGFont.caption)
                    .foregroundStyle(Color.zgTextTertiary)
            }
        }
        .padding(12)
        // Note: Glass effect is applied here, but in a List, it might be better to keep it subtle
        // or apply it to the row content if the list style interferes.
        // For sidebar, we'll stick to a clean look with the glass modifier.
        .glassCard(cornerRadius: 12)
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview {
    AppView(
        store: Store(
            initialState: AppFeature.State(
                trips: IdentifiedArray(uniqueElements: [
                    Trip(title: "Japan Adventure 2026"),
                    Trip(title: "Europe Road Trip"),
                    Trip(title: "Weekend in Goa")
                ])
            )
        ) {
            AppFeature()
        } withDependencies: {
            $0.databaseClient = .previewValue
        }
    )
}
