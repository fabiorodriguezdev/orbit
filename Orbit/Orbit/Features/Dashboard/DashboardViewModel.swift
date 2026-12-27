//
//  DashboardViewModel.swift
//  Orbit
//
//  Created by Fabio on 27/12/2026.
//

import Foundation
import Observation

struct FinancialSummary: Equatable, Sendable {
    var income: Decimal = 0
    var expenses: Decimal = 0

    var netCashFlow: Decimal { income - expenses }
}

@MainActor
@Observable
final class DashboardViewModel {
    enum State {
        case idle
        case loading
        case loaded([Transaction])
        case failed(String)
    }
    
    let currency = "EUR" //placeholder only EUR for now
    private(set) var state: State = .idle
    private let repository: any TransactionRepository
    private let calendar: Calendar
    private let now: () -> Date
    
    init(
        repository: any TransactionRepository,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { .now }
    ) {
        self.repository = repository
        self.calendar = calendar
        self.now = now
    }
    
    var period: Date { now() }
    
    /// Derived from the loaded transactions, so it can't get out of sync.
    var summary: FinancialSummary? {
        guard case .loaded(let transactions) = state else { return nil }
        let today = now()

        return transactions.reduce(into: FinancialSummary()) { summary, transaction in
            guard transaction.currency == currency,
                  calendar.isDate(transaction.date, equalTo: today, toGranularity: .month)
            else { return }

            switch transaction.kind {
            case .income: summary.income += transaction.amount
            case .expense: summary.expenses += transaction.amount
            }
        }
    }

    
    func load() async {
        // Only starts from idle or retry after a failure
        switch state {
        case .loading, .loaded: return
        case .idle, .failed: break
        }
        
        state = .loading
        
        do {
            let transactions = try await repository.fetchTransactions()
            try Task.checkCancellation()
            state = .loaded(transactions)
        } catch is CancellationError {
            state = .idle
        } catch {
            // Some APIs report cancellation with their own error type
            state = Task.isCancelled
            ? .idle
            : .failed("We couldn't load your transactions.")
        }
    }
}
