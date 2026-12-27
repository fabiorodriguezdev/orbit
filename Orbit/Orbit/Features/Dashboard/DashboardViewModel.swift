//
//  DashboardViewModel.swift
//  Orbit
//
//  Created by Fabio on 27/12/2026.
//

import Foundation
import Observation
@MainActor
@Observable
final class DashboardViewModel {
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
