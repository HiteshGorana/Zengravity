import Foundation

/// A common error type for the Zengravity application.
/// Conforms to Error and Equatable for use in TCA Actions.
struct ZengravityError: Error, Equatable, LocalizedError {
    let message: String
    
    var errorDescription: String? {
        message
    }
    
    init(_ message: String) {
        self.message = message
    }
}
