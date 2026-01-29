//
//  BiometricService.swift
//  Zengravity
//
//  Service for handling FaceID/TouchID authentication.
//

import LocalAuthentication
import Foundation

enum BiometricError: Error {
    case notAvailable
    case failed
    case canceled
    case unknown
}

actor BiometricService {
    private let context = LAContext()
    
    /// Checks if biometric authentication is available on the device.
    func canAuthenticate() -> Bool {
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    /// Requests biometric authentication.
    /// - Parameter reason: The string to display to the user explaining why auth is needed.
    /// - Returns: Boolean indicating success.
    func authenticateUser(reason: String = "Unlock Zengravity") async -> Bool {
        // Reset context to ensure a fresh prompt if needed (though creating a new context is often safer for retries)
        let context = LAContext() 
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            print("Biometrics not available: \(error?.localizedDescription ?? "Unknown error")")
            return false
        }
        
        return await withCheckedContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
                if success {
                    continuation.resume(returning: true)
                } else {
                    print("Authentication failed: \(authenticationError?.localizedDescription ?? "Unknown error")")
                    continuation.resume(returning: false)
                }
            }
        }
    }
}
