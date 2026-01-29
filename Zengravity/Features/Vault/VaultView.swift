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
    
    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 16)
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Secure Documents")
                        .font(ZGFont.title2)
                        .foregroundStyle(Color.zgTextPrimary)
                    
                    Text("Stored locally encrypted.")
                        .font(ZGFont.caption)
                        .foregroundStyle(Color.zgTextSecondary)
                }
                .padding(.horizontal)
                
                if store.documents.isEmpty {
                    ContentUnavailableView(
                        "Vault Empty",
                        systemImage: "lock.shield",
                        description: Text("Add passports, tickets, or insurance to keep them safe.")
                    )
                    .frame(height: 300)
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(store.documents) { doc in
                            SecureDocumentCard(document: doc)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.send(.view(.deleteDocumentTapped(doc.id)))
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical, 20)
        }
        .background(Color.zgBackground)
        .navigationTitle("The Vault")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    store.send(.view(.addDocumentTapped))
                } label: {
                    Image(systemName: "plus")
                        .font(ZGFont.headline)
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .onAppear {
            store.send(.view(.onAppear))
        }
    }
}

// MARK: - Components

struct SecureDocumentCard: View {
    let document: SecureDocument
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon(for: document.type))
                    .font(.title)
                    .foregroundStyle(Color.zgAccent)
                
                Spacer()
                
                Image(systemName: "lock.fill")
                    .font(.caption2)
                    .foregroundStyle(Color.zgTextTertiary)
            }
            
            Spacer()
            
            Text(document.title)
                .font(ZGFont.headline)
                .foregroundStyle(Color.zgTextPrimary)
                .lineLimit(2)
            
            Text(document.createdAt, format: .dateTime.year().month())
                .font(ZGFont.caption)
                .foregroundStyle(Color.zgTextSecondary)
        }
        .padding(16)
        .frame(height: 140)
        .frame(maxWidth: .infinity)
        .glassCard(cornerRadius: 16)
    }
    
    func icon(for type: SecureDocument.DocumentType) -> String {
        switch type {
        case .passport: return "person.text.rectangle.fill"
        case .ticket: return "airplane.departure"
        case .insurance: return "cross.case.fill"
        case .other: return "doc.text.fill"
        }
    }
}
