//
//  SecureStorageClient.swift
//  Zengravity
//
//  Manages the secure SQLite database for sensitive documents.
//  Note: Requires SQLCipher linkage for true encryption.
//

import Foundation
import GRDB
import ComposableArchitecture

/// Client for accessing the secure vault database.
@DependencyClient
struct SecureStorageClient {
    var initialize: @Sendable () async throws -> Void
    var saveDocument: @Sendable (SecureDocument) async throws -> Void
    var fetchDocuments: @Sendable (UUID) async throws -> [SecureDocument] // filtered by tripId
    var deleteDocument: @Sendable (UUID) async throws -> Void
}

extension DependencyValues {
    var secureStorageClient: SecureStorageClient {
        get { self[SecureStorageClient.self] }
        set { self[SecureStorageClient.self] = newValue }
    }
}

extension SecureStorageClient: DependencyKey {
    static let liveValue = SecureStorageClient.live()
    
    static func live() -> Self {
        let dbQueue = try! SecureDatabase.shared.queue
        
        return Self(
            initialize: {
                // Already initialized on shared access, but allows explicit start
                _ = SecureDatabase.shared
            },
            saveDocument: { document in
                try await dbQueue.write { db in
                    try document.save(db)
                }
            },
            fetchDocuments: { tripId in
                try await dbQueue.read { db in
                    try SecureDocument
                        .filter(Column("tripId") == tripId)
                        .fetchAll(db)
                }
            },
            deleteDocument: { id in
                try await dbQueue.write { db in
                    _ = try SecureDocument.deleteOne(db, id: id)
                    return
                }
            }
        )
    }
}

extension SecureStorageClient {
    static let previewValue = Self(
        initialize: {},
        saveDocument: { _ in },
        fetchDocuments: { _ in [] },
        deleteDocument: { _ in }
    )
}

// MARK: - Internal Database Management

final class SecureDatabase: Sendable {
    static let shared = try! SecureDatabase()
    
    let queue: DatabaseQueue
    
    init() throws {
        let fileManager = FileManager.default
        let appSupportURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let directoryURL = appSupportURL.appendingPathComponent("Zengravity/Secure", isDirectory: true)
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        
        let databaseURL = directoryURL.appendingPathComponent("vault.sqlite")
        
        var config = Configuration()
        config.prepareDatabase { db in
            try db.execute(sql: "PRAGMA journal_mode = WAL")
             // NOTE: Encryption key setting would go here if SQLCipher is available:
             // try db.usePassphrase("secret-key-from-keychain")
        }
        
        self.queue = try DatabaseQueue(path: databaseURL.path, configuration: config)
        
        try migrator.migrate(queue)
    }
    
    private var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()
        
        migrator.registerMigration("v1_secure_docs") { db in
            try db.create(table: "secure_documents") { t in
                t.primaryKey("id", .text)
                t.column("tripId", .text).notNull() // Not using foreign key to keep DBs decoupled? 
                                                    // Actually better to decouple if separate files.
                t.column("title", .text).notNull()
                t.column("type", .text).notNull() // passport, ticket, other
                t.column("data", .blob).notNull()
                t.column("createdAt", .datetime).notNull()
            }
        }
        
        return migrator
    }
}

// MARK: - Model

struct SecureDocument: Identifiable, Codable, Equatable, FetchableRecord, PersistableRecord {
    var id: UUID
    var tripId: UUID
    var title: String
    var type: DocumentType
    var data: Data
    var createdAt: Date
    
    enum DocumentType: String, Codable, Equatable {
        case passport
        case ticket
        case insurance
        case other
    }
}
