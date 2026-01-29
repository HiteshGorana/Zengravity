//
//  VaultFeature.swift
//  Zengravity
//
//  Reducer for the secure vault.
//

import ComposableArchitecture
import Foundation

@Reducer
struct VaultFeature {
    @ObservableState
    struct State: Equatable {
        var tripId: UUID
        var documents: [SecureDocument] = []
        var isLoading: Bool = false
        var errorMessage: String?
        
        // Add Document Sheet state could go here, or simple file picker
        // For macOS, we might use strict file importer
    }
    
    @CasePathable
    enum Action: Equatable {
        case view(ViewAction)
        case `internal`(InternalAction)
    }
    
    @CasePathable
    enum ViewAction: Equatable {
        case onAppear
        case addDocumentTapped
        case deleteDocumentTapped(UUID)
        case documentTapped(UUID) // Preview
    }
    
    @CasePathable
    enum InternalAction: Equatable {
        case documentsLoaded(Result<[SecureDocument], ZengravityError>)
        case documentAdded(Result<SecureDocument, ZengravityError>)
        case documentDeleted(Result<UUID, ZengravityError>)
    }
    
    @Dependency(\.secureStorageClient) var secureStorageClient
    
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .view(.onAppear):
                state.isLoading = true
                return .run { [tripId = state.tripId] send in
                    do {
                        let docs = try await secureStorageClient.fetchDocuments(tripId)
                        await send(.internal(.documentsLoaded(.success(docs))))
                    } catch {
                        await send(.internal(.documentsLoaded(.failure(ZengravityError(error.localizedDescription)))))
                    }
                }
                
            case .view(.addDocumentTapped):
                // In a real app, this would trigger a file picker or scanner.
                // For this implementation, we simulate adding a dummy document for demonstration
                // or we could implementing a proper file importer.
                // Let's implement a dummy add for now to prove structure.
                let newDoc = SecureDocument(
                    id: UUID(),
                    tripId: state.tripId,
                    title: "Passport Scan",
                    type: .passport,
                    data: Data(),
                    createdAt: Date()
                )
                return .run { send in
                    do {
                        try await secureStorageClient.saveDocument(newDoc)
                        await send(.internal(.documentAdded(.success(newDoc))))
                    } catch {
                        await send(.internal(.documentAdded(.failure(ZengravityError(error.localizedDescription)))))
                    }
                }
                
            case .view(.deleteDocumentTapped(let id)):
                return .run { send in
                    do {
                        try await secureStorageClient.deleteDocument(id)
                        await send(.internal(.documentDeleted(.success(id))))
                    } catch {
                        await send(.internal(.documentDeleted(.failure(ZengravityError(error.localizedDescription)))))
                    }
                }
                
            case .view(.documentTapped):
                // Preview logic
                return .none
                
            case .internal(.documentsLoaded(.success(let docs))):
                state.isLoading = false
                state.documents = docs
                return .none
                
            case .internal(.documentsLoaded(.failure(let error))):
                state.isLoading = false
                state.errorMessage = error.localizedDescription
                return .none
                
            case .internal(.documentAdded(.success(let doc))):
                state.documents.append(doc)
                return .none
                
            case .internal(.documentAdded(.failure(let error))):
                state.errorMessage = "Failed to add doc: \(error.localizedDescription)"
                return .none
                
            case .internal(.documentDeleted(.success(let id))):
                state.documents.removeAll { $0.id == id }
                return .none
                
            case .internal(.documentDeleted(.failure(let error))):
                state.errorMessage = "Failed to delete: \(error.localizedDescription)"
                return .none
            }
        }
    }
}


