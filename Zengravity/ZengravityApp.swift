//
//  ZengravityApp.swift
//  Zengravity
//
//  Offline-first travel manager using TCA and GRDB.
//

import SwiftUI
import ComposableArchitecture

@main
struct ZengravityApp: App {
    /// The root store for the entire application
    static let store = Store(initialState: AppFeature.State()) {
        AppFeature()
    }
    
    var body: some Scene {
        WindowGroup {
            AppView(store: Self.store)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .commands {
            // Add keyboard shortcuts
            CommandGroup(replacing: .newItem) {
                Button("New Trip") {
                    Self.store.send(.view(.addTripButtonTapped))
                }
                .keyboardShortcut("n", modifiers: .command)
            }
        }
    }
}
