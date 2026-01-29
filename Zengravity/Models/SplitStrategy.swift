//
//  SplitStrategy.swift
//  Zengravity
//
//  Defines how an expense is split among trip members.
//

import Foundation

enum SplitStrategy: Equatable, Hashable, Codable, Sendable {
    case equal
    case percentage([UUID: Double]) // MemberID: Percentage (0.0 - 1.0)
    case exact([UUID: Decimal])     // MemberID: Exact Amount
    case shares([UUID: Int])        // MemberID: Number of shares (e.g. 2 for couples)
}

extension SplitStrategy {
    /// verifying the total matches (for percentage and exact)
    var isValid: Bool {
        switch self {
        case .equal:
            return true
        case .percentage(let distribution):
            // Tolerating small floating point errors
            let total = distribution.values.reduce(0, +)
            return abs(total - 1.0) < 0.01
        case .exact(let distribution):
            // Validating exact amounts requires knowing the total expense amount,
            // so we can't validate isolation strictly without context.
            // But we can check for non-negatives.
            return distribution.values.allSatisfy { $0 >= 0 }
        case .shares(let distribution):
            return distribution.values.allSatisfy { $0 > 0 }
        }
    }
}
