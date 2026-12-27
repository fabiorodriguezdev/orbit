//
//  DashboardViewModelTests.swift
//  OrbitTests
//
//  Created by Fabio on 27/12/2026.
//

import Testing
@testable import Orbit

private struct FailingTransactionRepository: TransactionRepository {
    struct Failure: Error {}

    func fetchTransactions() async throws -> [Orbit.Transaction] {
        throw Failure()
    }
}

@MainActor
struct DashboardViewModelTests {
    @Test func loadsTransactions() async {
        let viewModel = DashboardViewModel(repository: MockTransactionRepository())

        await viewModel.load()

        guard case .loaded(let transactions) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(transactions.count == 6)
    }

    @Test func showsFailureWhenFetchThrows() async {
        let viewModel = DashboardViewModel(repository: FailingTransactionRepository())

        await viewModel.load()

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }
    }
}
