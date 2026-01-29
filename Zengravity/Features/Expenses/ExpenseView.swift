//
//  ExpenseView.swift
//  Zengravity
//
//  View for managing trip expenses.
//

import SwiftUI
import ComposableArchitecture

struct ExpenseView: View {
    @Bindable var store: StoreOf<ExpenseFeature>
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Dashboard Header
                dashboardHeader
                
                // Settlements
                if !store.debts.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Settlements")
                            .font(ZGFont.title3)
                            .foregroundStyle(Color.zgTextSecondary)
                            .padding(.horizontal)
                        
                        ForEach(store.debts) { debt in
                            SettlementRow(debt: debt)
                        }
                    }
                } else if !store.expenses.isEmpty {
                    Text("All settled up! 🎉")
                        .font(ZGFont.headline)
                        .foregroundStyle(Color.zgSuccess)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                        .glassCard()
                        .padding(.horizontal)
                }
                
                // History
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Recent Activity")
                            .font(ZGFont.title3)
                            .foregroundStyle(Color.zgTextSecondary)
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    if store.expenses.isEmpty {
                        ContentUnavailableView("No Expenses", systemImage: "creditcard")
                            .frame(height: 200)
                    } else {
                        ForEach(store.expenses) { expense in
                            ExpenseRow(expense: expense) {
                                store.send(.view(.deleteExpenseTapped(expense.id)))
                            }
                        }
                    }
                }
            }
            .padding(.vertical, 20)
            .padding(.bottom, 60)
        }
        .background(Color.zgBackground)
        .navigationTitle("Expenses")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    store.send(.view(.addExpenseTapped))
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
    
    // MARK: - Subviews
    
    private var dashboardHeader: some View {
        VStack(spacing: 20) {
            // Stats Grid
            HStack(spacing: 16) {
                StatCard(
                    title: "Total Spent",
                    value: store.expenses.reduce(0) { $0 + $1.amount },
                    color: Color.zgAccent
                )
                
                StatCard(
                    title: "My Balance",
                    value: myBalance,
                    color: myBalance >= 0 ? Color.zgSuccess : Color.zgError,
                    showSign: true
                )
            }
            .padding(.horizontal)
            
            // Members
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(store.members) { member in
                        VStack(spacing: 8) {
                            Circle()
                                .fill(member.isCurrentUser ? Color.zgAccent : Color.gray.opacity(0.3))
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Text(member.name.prefix(1))
                                        .font(ZGFont.headline)
                                        .foregroundStyle(.white)
                                )
                            
                            Text(member.name)
                                .font(ZGFont.caption)
                                .foregroundStyle(Color.zgTextSecondary)
                        }
                    }
                    
                    Button {
                        // Add member action
                    } label: {
                        VStack(spacing: 8) {
                            Circle()
                                .strokeBorder(Color.zgTextTertiary, style: StrokeStyle(lineWidth: 1, dash: [4]))
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Image(systemName: "plus")
                                        .foregroundStyle(Color.zgTextSecondary)
                                )
                            Text("Invite")
                                .font(ZGFont.caption)
                                .foregroundStyle(Color.zgTextSecondary)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var myBalance: Decimal {
        guard let myId = store.members.first(where: { $0.isCurrentUser })?.id else { return 0 }
        let credit = store.debts.filter { $0.to == myId }.reduce(0) { $0 + $1.amount }
        let debt = store.debts.filter { $0.from == myId }.reduce(0) { $0 + $1.amount }
        return credit - debt
    }
}

// MARK: - Components

struct StatCard: View {
    let title: String
    let value: Decimal
    let color: Color
    var showSign: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(ZGFont.caption)
                .foregroundStyle(Color.zgTextSecondary)
            
            Text(value, format: .currency(code: "USD").sign(strategy: showSign ? .always() : .automatic))
                .font(ZGFont.title2)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .glassCard()
    }
}

struct SettlementRow: View {
    let debt: ExpenseFeature.State.Debt
    
    var body: some View {
        HStack {
            // Avatar placeholders
            Circle()
                .fill(Color.zgError.opacity(0.2))
                .frame(width: 32, height: 32)
                .overlay(Text("D").font(.caption)) // Debtor
            
            Image(systemName: "arrow.right")
                .font(.caption)
                .foregroundStyle(Color.zgTextTertiary)
            
            Circle()
                .fill(Color.zgSuccess.opacity(0.2))
                .frame(width: 32, height: 32)
                .overlay(Text("C").font(.caption)) // Creditor
            
            Spacer()
            
            Text(debt.amount, format: .currency(code: "USD"))
                .font(ZGFont.headline)
                .foregroundStyle(Color.zgTextPrimary)
        }
        .listItemStyle()
        .padding(.horizontal)
    }
}

struct ExpenseRow: View {
    let expense: Expense
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.description)
                    .font(ZGFont.headline)
                    .foregroundStyle(Color.zgTextPrimary)
                
                Text("Paid by \(expense.payerId.uuidString.prefix(4))")
                    .font(ZGFont.caption)
                    .foregroundStyle(Color.zgTextSecondary)
            }
            
            Spacer()
            
            Text(expense.amount, format: .currency(code: expense.currencyCode))
                .font(ZGFont.headline)
                .foregroundStyle(Color.zgTextPrimary)
        }
        .listItemStyle()
        .padding(.horizontal)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
