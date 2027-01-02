//
//  TransactionsViewModel.swift
//  Orbit
//
//  Created by Fabio on 29/12/2026.
//

import Foundation
import Observation

nonisolated struct TransactionSection: Identifiable, Equatable, Sendable {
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
    var searchText = ""
    /// The last finished search and the query that produced it.
    private var searchResult: (query: String, sections: [TransactionSection])?
    let calendar: Calendar
    private let repository: any TransactionRepository

    init(repository: any TransactionRepository, calendar: Calendar = .current) {
        self.repository = repository
        self.calendar = calendar
    }

    var normalizedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// `nil` while there is nothing valid to show for the current query.
    var visibleSections: [TransactionSection]? {
        guard case .loaded(let sections) = state else { return nil }

        let query = normalizedQuery
        if query.isEmpty { return sections }
        guard let searchResult, searchResult.query == query else { return nil }
        return searchResult.sections
    }

    func search(for query: String) async {
        guard !query.isEmpty, case .loaded(let sections) = state else { return }

        do {
            let matches = try await Self.filterSections(sections, matching: query)
            try Task.checkCancellation()
            // The user may have typed more while we were filtering
            guard query == normalizedQuery else { return }
            searchResult = (query, matches)
        } catch {
            // Only cancellation can be thrown, and a newer search replaces this one
        }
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

    /// Filters the prepared sections, so there's no sorting or regrouping.
    @concurrent
    private static func filterSections(
        _ sections: [TransactionSection],
        matching query: String
    ) async throws -> [TransactionSection] {
        var result: [TransactionSection] = []

        for section in sections {
            var matches: [Transaction] = []

            for transaction in section.transactions {
                try Task.checkCancellation()
                if transaction.merchant.localizedStandardContains(query) {
                    matches.append(transaction)
                }
            }

            if !matches.isEmpty {
                result.append(TransactionSection(date: section.date, transactions: matches))
            }
        }
        return result
    }
}
