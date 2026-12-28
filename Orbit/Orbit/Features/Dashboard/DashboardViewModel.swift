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

struct CategorySpending: Identifiable, Equatable, Sendable {
    let category: TransactionCategory
    let amount: Decimal

    var id: TransactionCategory { category }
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

        return inCurrentMonth(transactions)
            .reduce(into: FinancialSummary()) { summary, transaction in
                switch transaction.kind {
                case .income: summary.income += transaction.amount
                case .expense: summary.expenses += transaction.amount
                }
            }
    }
    
    /// Expenses per category, highest first.
    var spendingBreakdown: [CategorySpending] {
        guard case .loaded(let transactions) = state else { return [] }

        let totals = inCurrentMonth(transactions)
            .filter { $0.kind == .expense }
            .reduce(into: [TransactionCategory: Decimal]()) { totals, transaction in
                totals[transaction.category, default: 0] += transaction.amount
            }

        // Starting from allCases makes ties follow the declaration order
        return TransactionCategory.allCases.enumerated()
            .compactMap { index, category in
                totals[category].map {
                    (index: index, item: CategorySpending(category: category, amount: $0))
                }
            }
            .sorted {
                if $0.item.amount == $1.item.amount { return $0.index < $1.index }
                return $0.item.amount > $1.item.amount
            }
            .map(\.item)
    }

    var recentTransactions: [Transaction] {
        guard case .loaded(let transactions) = state else { return [] }

        let newestFirst = inCurrentMonth(transactions).sorted {
            // The ID breaks ties, so equal dates keep a consistent order
            if $0.date == $1.date { return $0.id.uuidString < $1.id.uuidString }
            return $0.date > $1.date
        }
        return Array(newestFirst.prefix(Self.recentLimit))
    }

    private static let recentLimit = 4

    /// One filter for the summary and the list.
    private func inCurrentMonth(_ transactions: [Transaction]) -> [Transaction] {
        let today = now()

        return transactions.filter {
            $0.currency == currency
                && calendar.isDate($0.date, equalTo: today, toGranularity: .month)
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
