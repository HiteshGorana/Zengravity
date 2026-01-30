//
//  AddItemSheet.swift
//  Zengravity
//
//  Modal sheet for adding/editing itinerary items.
//

import SwiftUI
import ComposableArchitecture

/// A sheet view for adding or editing an itinerary item.
struct AddItemSheet: View {
    @Bindable var store: StoreOf<AddItemFeature>
    
    @FocusState private var focusedField: Field?
    
    private enum Field: Hashable {
        case title
        case description
        case locationLat
        case locationLng
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Activity title", text: $store.title)
                        .focused($focusedField, equals: .title)
#if os(iOS)
                        .textInputAutocapitalization(.words)
#endif

                    
                    DatePicker(
                        "Start time",
                        selection: $store.startTime,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }
                
                Section("Details") {
                    TextField("Description (optional)", text: $store.description, axis: .vertical)
                        .focused($focusedField, equals: .description)
                        .lineLimit(3...6)
                }
                
                Section("Location (Optional)") {
                    HStack {
                        TextField("Latitude", text: $store.locationLat)
                            .focused($focusedField, equals: .locationLat)
#if os(iOS)
                            .keyboardType(.numbersAndPunctuation)
#endif

                        
                        TextField("Longitude", text: $store.locationLng)
                            .focused($focusedField, equals: .locationLng)
#if os(iOS)
                            .keyboardType(.numbersAndPunctuation)
#endif

                    }
                    
                    if !store.locationLat.isEmpty || !store.locationLng.isEmpty {
                        if Double(store.locationLat) == nil || Double(store.locationLng) == nil {
                            Text("Enter valid coordinates (e.g., 35.6762, 139.6503)")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(store.navigationTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        store.send(.cancelButtonTapped)
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.send(.saveButtonTapped)
                    }
                    .disabled(!store.isValid)
                    .fontWeight(.semibold)
                    .tint(Color.zgAccent)
                }
            }
            .onAppear {
                focusedField = .title
            }
        }
        .frame(minWidth: 400, minHeight: 350)
    }
}

// MARK: - Preview

#Preview("Add Mode") {
    AddItemSheet(
        store: Store(
            initialState: AddItemFeature.State(
                tripId: UUID(),
                mode: .add
            )
        ) {
            AddItemFeature()
        }
    )
}

#Preview("Edit Mode") {
    AddItemSheet(
        store: Store(
            initialState: AddItemFeature.State(
                tripId: UUID(),
                mode: .edit(ItineraryItem(
                    tripId: UUID(),
                    startTime: Date(),
                    title: "Visit Sensoji Temple",
                    description: "Arrive early to avoid crowds",
                    locationLat: 35.7148,
                    locationLng: 139.7967
                ))
            )
        ) {
            AddItemFeature()
        }
    )
}
