//
//  TransactionsViewModelTests.swift
//  OrbitTests
//
//  Created by Fabio on 29/12/2026.
//

import Foundation
import Testing
@testable import Orbit

nonisolated private struct StubTransactionRepository: TransactionRepository {
    let transactions: [Orbit.Transaction]

    func fetchTransactions() async throws -> [Orbit.Transaction] { transactions }
}

nonisolated private struct FailingTransactionRepository: TransactionRepository {
    struct Failure: Error {}

    func fetchTransactions() async throws -> [Orbit.Transaction] {
        throw Failure()
    }
}

@MainActor
struct TransactionsViewModelTests {
    private let baseDate = Date(timeIntervalSince1970: 1_800_000_000)

    private func transaction(
        daysAgo: Int,
        currency: String = "EUR",
        id: UUID = UUID()
    ) throws -> Orbit.Transaction {
        try Orbit.Transaction(
            id: id, amount: 10, currency: currency, merchant: "Test",
            date: baseDate.addingTimeInterval(TimeInterval(-daysAgo * 86_400)),
            category: .other, kind: .expense, status: .booked)
    }

    private func load(_ transactions: [Orbit.Transaction]) async throws -> [Orbit.Transaction] {
        let viewModel = TransactionsViewModel(
            repository: StubTransactionRepository(transactions: transactions))
        await viewModel.load()

        var loaded: [Orbit.Transaction]?
        if case .loaded(let result) = viewModel.state { loaded = result }
        return try #require(loaded)
    }

    @Test func sortsNewestFirst() async throws {
        let input = try [3, 1, 2].map { try transaction(daysAgo: $0) }

        let result = try await load(input)

        #expect(result == [input[1], input[2], input[0]])
    }

    @Test func equalDatesHaveDeterministicOrder() async throws {
        let first = try transaction(daysAgo: 0)
        let second = try transaction(daysAgo: 0)

        let original = try await load([first, second])
        let reversed = try await load([second, first])

        #expect(original == reversed)
    }

    @Test func keepsAllCurrenciesAndMonths() async throws {
        let input = try [
            transaction(daysAgo: 0),
            transaction(daysAgo: 1, currency: "USD"),
            transaction(daysAgo: 90)
        ]

        let result = try await load(input)

        #expect(result == input)
    }

    @Test func emptyDataIsLoaded() async throws {
        let result = try await load([])

        #expect(result.isEmpty)
    }

    @Test func showsFailureWhenFetchThrows() async {
        let viewModel = TransactionsViewModel(repository: FailingTransactionRepository())

        await viewModel.load()

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }
    }

    @Test func largeDatasetKeepsEveryTransaction() async throws {
        let input = try (0..<10_000).map { try transaction(daysAgo: $0 % 365) }

        let result = try await load(input.shuffled())

        #expect(result.count == input.count)
        #expect(Set(result.map(\.id)) == Set(input.map(\.id)))
        #expect(zip(result, result.dropFirst()).allSatisfy { $0.date >= $1.date })
    }
}
