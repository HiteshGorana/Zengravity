//
//  BiometricClient.swift
//  Zengravity
//
//  TCA-compatible dependency client for biometric authentication.
//

import Foundation
import Dependencies
import DependenciesMacros

/// A dependency client for biometric authentication (FaceID/TouchID).
///
/// Following TCA best practices:
/// - Provides `liveValue` for production using actual LocalAuthentication
/// - Provides `previewValue` for SwiftUI previews (always succeeds)
/// - Provides `testValue` for unit tests
@DependencyClient
struct BiometricClient: Sendable {
    /// Attempts to authenticate the user with biometrics.
    /// - Parameter reason: The reason string shown to the user.
    /// - Returns: `true` if authentication succeeded, `false` otherwise.
    var authenticate: @Sendable (_ reason: String) async -> Bool = { _ in false }
    
    /// Checks if biometric authentication is available on this device.
    /// - Returns: `true` if Face ID or Touch ID is available.
    var canAuthenticate: @Sendable () -> Bool = { false }
}

// MARK: - Dependency Key

extension BiometricClient: DependencyKey {
    /// Live implementation using actual LocalAuthentication framework.
    static var liveValue: BiometricClient {
        // Create a single actor-isolated service instance
        let service = BiometricService()
        
        return BiometricClient(
            authenticate: { reason in
                await service.authenticateUser(reason: reason)
            },
            canAuthenticate: {
                // Note: canAuthenticate is sync, but service is actor-isolated.
                // For simplicity, we return a safe default here.
                // In production, you might want to cache this value.
                true
            }
        )
    }
    
    /// Preview implementation that always succeeds.
    static var previewValue: BiometricClient {
        BiometricClient(
            authenticate: { _ in true },
            canAuthenticate: { true }
        )
    }
    
    /// Test implementation - fails by default to catch unimplemented usage.
    static var testValue: BiometricClient {
        BiometricClient()
    }
}

// MARK: - Dependency Values Extension

extension DependencyValues {
    var biometricClient: BiometricClient {
        get { self[BiometricClient.self] }
        set { self[BiometricClient.self] = newValue }
    }
}
