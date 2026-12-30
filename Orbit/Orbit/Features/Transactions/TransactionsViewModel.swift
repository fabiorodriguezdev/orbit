//
//  TransactionsViewModel.swift
//  Orbit
//
//  Created by Fabio on 29/12/2026.
//

import Foundation
import Observation

struct TransactionSection: Identifiable, Equatable, Sendable {
    /// Start of the calendar day.
    let date: Date
    let transactions: [Transaction]

    var id: Date { date }
}

@MainActor
@Observable
final class TransactionsViewModel {
    enum State {
        case idle
        case loading
        case loaded([TransactionSection])
        case failed(String)
    }

    private(set) var state: State = .idle
    let calendar: Calendar
    private let repository: any TransactionRepository

    init(repository: any TransactionRepository, calendar: Calendar = .current) {
        self.repository = repository
        self.calendar = calendar
    }

    func load() async {
        switch state {
        case .loading, .loaded: return
        case .idle, .failed: break
        }

        state = .loading

        do {
            let transactions = try await repository.fetchTransactions()
            try Task.checkCancellation()
            let sections = await Self.makeSections(transactions, calendar: calendar)
            try Task.checkCancellation()
            state = .loaded(sections)
        } catch is CancellationError {
            state = .idle
        } catch {
            state = Task.isCancelled
                ? .idle
                : .failed("We couldn't load your transactions.")
        }
    }

    /// Sorts once, then groups in a single pass, off the main actor.
    @concurrent
    private static func makeSections(
        _ transactions: [Transaction],
        calendar: Calendar
    ) async -> [TransactionSection] {
        let sorted = transactions.sorted {
            // The ID breaks ties, so equal dates have a deterministic order
            if $0.date == $1.date { return $0.id < $1.id }
            return $0.date > $1.date
        }

        var sections: [TransactionSection] = []
        var currentDay: Date?
        var rows: [Transaction] = []

        // Sorted input means each day's transactions are next to each other
        for transaction in sorted {
            let day = calendar.startOfDay(for: transaction.date)

            if day != currentDay {
                if let currentDay {
                    sections.append(TransactionSection(date: currentDay, transactions: rows))
                }
                currentDay = day
                rows = []
            }
            rows.append(transaction)
        }

        if let currentDay {
            sections.append(TransactionSection(date: currentDay, transactions: rows))
        }
        return sections
    }
}

