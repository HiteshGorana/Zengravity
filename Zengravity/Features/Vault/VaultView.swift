//
//  VaultView.swift
//  Zengravity
//
//  View for managing secure documents.
//

import SwiftUI
import ComposableArchitecture

struct VaultView: View {
    @Bindable var store: StoreOf<VaultFeature>
    
    var body: some View {
        Form {
            Section {
                if store.documents.isEmpty {
                    ContentUnavailableView("Unlock to Add Docs", systemImage: "lock.shield")
                } else {
                    ForEach(store.documents) { doc in
                        HStack {
                            Image(systemName: icon(for: doc.type))
                                .font(.title2)
                                .foregroundStyle(Color.zgAccent)
                            
                            VStack(alignment: .leading) {
                                Text(doc.title)
                                    .font(.headline)
                                Text(doc.createdAt, format: .dateTime.year().month().day())
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                store.send(.view(.deleteDocumentTapped(doc.id)))
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            } header: {
                Text("Secure Documents")
            } footer: {
                Text("Documents are stored securely on your device.")
            }
        }
        .navigationTitle("The Vault")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    store.send(.view(.addDocumentTapped))
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .onAppear {
            store.send(.view(.onAppear))
        }
    }
    
    func icon(for type: SecureDocument.DocumentType) -> String {
        switch type {
        case .passport: return "person.text.rectangle"
        case .ticket: return "airplane.departure"
        case .insurance: return "cross.case"
        case .other: return "doc.text"
        }
    }
}
