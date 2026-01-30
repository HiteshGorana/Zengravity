//
//  ExpenseFeature.swift
//  Zengravity
//
//  Feature for managing trip expenses and calculating split debts.
//

import ComposableArchitecture
import Foundation
import Supabase

@Reducer
struct ExpenseFeature {
    // MARK: - State
    
    @ObservableState
    struct State: Equatable {
        var tripId: UUID
        var expenses: IdentifiedArrayOf<Expense> = []
        var members: IdentifiedArrayOf<TripMember> = [] // Need to fetch members
        var isLoading: Bool = false
        var errorMessage: String?
        
        // Navigation / Sheets
        // var addExpenseSheet: PresentationState<AddExpenseFeature.State>? // TODO: Add expense feature later if complex
        
        var debts: [Debt] = [] // Calculated debts
        
        /// Pre-computed balance for current user to avoid recalculation in view body.
        var myBalance: Decimal {
            guard let myId = members.first(where: { $0.isCurrentUser })?.id else { return 0 }
            let credit = debts.filter { $0.to == myId }.reduce(0) { $0 + $1.amount }
            let debt = debts.filter { $0.from == myId }.reduce(0) { $0 + $1.amount }
            return credit - debt
        }
        
        /// Total spent across all expenses.
        var totalSpent: Decimal {
            expenses.reduce(0) { $0 + $1.amount }
        }
        
        struct Debt: Equatable, Identifiable {
            var id: String { "\(from.uuidString)-\(to.uuidString)" }
            var from: UUID
            var to: UUID
            var amount: Decimal
        }
    }
    
    // MARK: - Actions
    
    @CasePathable
    enum Action: Equatable {
        case view(ViewAction)
        case `internal`(InternalAction)
        case delegate(DelegateAction)
    }
    
    @CasePathable
    enum ViewAction: Equatable {
        case onAppear
        case addExpenseTapped
        case deleteExpenseTapped(UUID)
    }
    
    @CasePathable
    enum InternalAction: Equatable {
        case expensesLoaded(Result<[Expense], ZengravityError>)
        case membersLoaded(Result<[TripMember], ZengravityError>)
        case expenseDeleted(Result<UUID, ZengravityError>)
    }
    
    @CasePathable
    enum DelegateAction: Equatable {
        case errorOccurred(String)
    }
    
    // MARK: - Dependencies
    
    @Dependency(\.databaseClient) var databaseClient
    @Dependency(\.uuid) var uuid
    
    // MARK: - Reducer Body
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .view(let viewAction):
                switch viewAction {
                case .onAppear:
                    state.isLoading = true
                    return .run { [tripId = state.tripId] send in
                        do {
                            // Parallel fetch
                            async let expenses = databaseClient.fetchExpenses(tripId)
                            // async let members = databaseClient.fetchMembers(tripId) // Assuming this exists or mocked
                            
                            await send(.internal(.expensesLoaded(.success(try await expenses))))
                            // await send(.internal(.membersLoaded(.success(try await members))))
                        } catch {
                            await send(.internal(.expensesLoaded(.failure(ZengravityError(error.localizedDescription)))))
                        }
                    }
                    
                case .addExpenseTapped:
                    // For now, let's just create a dummy expense to test the flow
                    // In real implementation, this opens a sheet
                    let expense = Expense(
                        tripId: state.tripId,
                        amount: Decimal(Int.random(in: 10...100)),
                        payerId: UUID(), // Should be current user or selected member
                        description: "Lunch"
                    )
                    return .run { send in
                        // optimistic?
                        try await databaseClient.saveExpense(expense)
                        await send(.view(.onAppear)) // Refresh
                    } catch: { error, send in
                         // handle error
                    }
                    
                case .deleteExpenseTapped(let id):
                    state.expenses.remove(id: id)
                    return .run { send in
                        do {
                            try await databaseClient.deleteExpense(id)
                            await send(.internal(.expenseDeleted(.success(id))))
                        } catch {
                            await send(.internal(.expenseDeleted(.failure(ZengravityError(error.localizedDescription)))))
                        }
                    }
                }
                
            case .internal(let internalAction):
                switch internalAction {
                case .expensesLoaded(.success(let expenses)):
                    state.isLoading = false
                    state.expenses = IdentifiedArray(uniqueElements: expenses)
                    state.debts = calculateDebts(expenses: expenses, members: state.members)
                    return .none
                    
                case .expensesLoaded(.failure(let error)):
                    state.isLoading = false
                    state.errorMessage = error.message
                    return .none
                    
                case .membersLoaded(.success(let members)):
                    state.members = IdentifiedArray(uniqueElements: members)
                    // Recalculate debts if members loaded after expenses
                    state.debts = calculateDebts(expenses: state.expenses.elements, members: state.members)
                    return .none
                    
                case .membersLoaded(.failure):
                    // Handle member load fail
                    return .none
                    
                case .expenseDeleted(.success):
                    return .none
                    
                case .expenseDeleted(.failure(let error)):
                     state.errorMessage = "Failed to delete: \(error.message)"
                     return .none
                }
                
            case .delegate:
                return .none
            }
        }
    }
    
    // MARK: - Logic
    
    func calculateDebts(expenses: [Expense], members: IdentifiedArrayOf<TripMember>) -> [State.Debt] {
        // 1. Calculate Net Balances
        var balances: [UUID: Decimal] = [:]
        
        for expense in expenses {
            // Payer gains credit (positive)
            balances[expense.payerId, default: 0] += expense.amount
            
            // Participants incur debt (negative)
            switch expense.splitStrategy {
            case .equal:
                let participants = expense.participantIds.isEmpty ? [expense.payerId] : expense.participantIds
                guard !participants.isEmpty else { continue }
                
                let share = expense.amount / Decimal(participants.count)
                for person in participants {
                    balances[person, default: 0] -= share
                }
                
            case .exact(let distribution):
                for (person, amount) in distribution {
                   balances[person, default: 0] -= amount
                }
                
            case .percentage(let distribution):
                for (person, percent) in distribution {
                    let amount = expense.amount * Decimal(percent)
                    balances[person, default: 0] -= amount
                }
                
            case .shares(let distribution):
                let totalShares = distribution.values.reduce(0, +)
                guard totalShares > 0 else { continue }
                let amountPerShare = expense.amount / Decimal(totalShares)
                
                for (person, shares) in distribution {
                    balances[person, default: 0] -= amountPerShare * Decimal(shares)
                }
            }
        }
        
        // 2. Separate Debtors and Creditors
        var debtors: [(id: UUID, amount: Decimal)] = []
        var creditors: [(id: UUID, amount: Decimal)] = []
        
        for (person, balance) in balances {
            // Round to 2 decimal places to avoid floating point dust
            // Custom rounding helper or simple check
            if balance < -0.01 {
                debtors.append((person, balance))
            } else if balance > 0.01 {
                creditors.append((person, balance))
            }
        }
        
        // 3. Greedy Matching
        debtors.sort { $0.amount < $1.amount } // Most negative first (largest debt)
        creditors.sort { $0.amount > $1.amount } // Most positive first (largest credit)
        
        var debts: [State.Debt] = []
        var debtorIdx = 0
        var creditorIdx = 0
        
        while debtorIdx < debtors.count && creditorIdx < creditors.count {
            let debtor = debtors[debtorIdx]
            let creditor = creditors[creditorIdx]
            
            let debtAmount = abs(debtor.amount)
            let creditAmount = creditor.amount
            
            let transferAmount = min(debtAmount, creditAmount)
            
            debts.append(State.Debt(from: debtor.id, to: creditor.id, amount: transferAmount))
            
            // Adjust remaining
            debtors[debtorIdx].amount += transferAmount
            creditors[creditorIdx].amount -= transferAmount
            
            if abs(debtors[debtorIdx].amount) < 0.01 {
                debtorIdx += 1
            }
            
            if creditors[creditorIdx].amount < 0.01 {
                creditorIdx += 1
            }
        }
        
        return debts
    }
}
