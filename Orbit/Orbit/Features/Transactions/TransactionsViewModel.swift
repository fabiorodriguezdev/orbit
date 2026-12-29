//
//  TransactionsViewModel.swift
//  Orbit
//
//  Created by Fabio on 29/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class TransactionsViewModel {
    enum State {
        case idle
        case loading
        case loaded([Transaction])
        case failed(String)
    }

    private(set) var state: State = .idle
    private let repository: any TransactionRepository

    init(repository: any TransactionRepository) {
        self.repository = repository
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
            let sorted = await Self.newestFirst(transactions)
            try Task.checkCancellation()
            state = .loaded(sorted)
        } catch is CancellationError {
            state = .idle
        } catch {
            state = Task.isCancelled
                ? .idle
                : .failed("We couldn't load your transactions.")
        }
    }

    /// Runs off the main actor, so large histories don't block the UI.
    @concurrent
    private static func newestFirst(
        _ transactions: [Transaction]
    ) async -> [Transaction] {
        transactions.sorted {
            // The ID breaks ties, so equal dates have a deterministic order
            if $0.date == $1.date { return $0.id < $1.id }
            return $0.date > $1.date
        }
    }
}
