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
        Form {
            Section("Balances") {
                if store.debts.isEmpty {
                   Text("All settled up!")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.debts) { debt in
                        HStack {
                            // TODO: Resolve names from IDs
                            Text(debt.from.uuidString.prefix(4))
                            Image(systemName: "arrow.right")
                                .font(.caption)
                            Text(debt.to.uuidString.prefix(4))
                            Spacer()
                            Text(debt.amount, format: .currency(code: "USD"))
                                .bold()
                        }
                    }
                }
            }
            
            Section("History") {
                if store.expenses.isEmpty {
                    ContentUnavailableView("No Expenses", systemImage: "creditcard")
                } else {
                    ForEach(store.expenses) { expense in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(expense.description)
                                    .font(.headline)
                                Text("Paid by \(expense.payerId.uuidString.prefix(4))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(expense.amount, format: .currency(code: expense.currencyCode))
                                .bold()
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                store.send(.view(.deleteExpenseTapped(expense.id)))
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Expenses")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    store.send(.view(.addExpenseTapped))
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .onAppear {
            store.send(.view(.onAppear))
        }
    }
}
