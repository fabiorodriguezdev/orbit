//
//  DashboardViewModelTests.swift
//  OrbitTests
//
//  Created by Fabio on 27/12/2026.
//

import Foundation
import Testing
@testable import Orbit

private struct FailingTransactionRepository: TransactionRepository {
    struct Failure: Error {}

    func fetchTransactions() async throws -> [Orbit.Transaction] {
        throw Failure()
    }
}

private struct StubTransactionRepository: TransactionRepository {
    let transactions: [Orbit.Transaction]

    func fetchTransactions() async throws -> [Orbit.Transaction] { transactions }
}

@MainActor
struct DashboardViewModelTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month,
                                                        day: day, hour: 12)))
    }

    private func loadedViewModel(
        repository: any TransactionRepository,
        now: Date
    ) async -> DashboardViewModel {
        let viewModel = DashboardViewModel(repository: repository,
                                           calendar: calendar, now: { now })
        await viewModel.load()
        return viewModel
    }

    @Test func loadsAllMockTransactions() async throws {
        let today = try date(2026, 12, 15)
        let viewModel = await loadedViewModel(
            repository: MockTransactionRepository(referenceDate: today), now: today)

        guard case .loaded(let transactions) = viewModel.state else {
            Issue.record("Expected .loaded")
            return
        }
        #expect(transactions.count == 6)
    }

    @Test func calculatesMonthlyTotals() async throws {
        let today = try date(2026, 12, 15)
        let viewModel = await loadedViewModel(
            repository: MockTransactionRepository(referenceDate: today), now: today)

        let summary = try #require(viewModel.summary)
        #expect(summary.income == 2500)
        #expect(summary.expenses == Decimal(14_128) / 100)
        #expect(summary.netCashFlow == Decimal(235_872) / 100)
    }

    @Test func excludesOtherMonths() async throws {
        let repository = MockTransactionRepository(referenceDate: try date(2026, 12, 15))
        let viewModel = await loadedViewModel(repository: repository,
                                              now: try date(2027, 1, 15))

        #expect(viewModel.summary == FinancialSummary())
    }

    @Test func excludesOtherCurrencies() async throws {
        let today = try date(2026, 12, 15)
        let dollars = try Orbit.Transaction(
            amount: 10, currency: "USD", merchant: "Coffee shop", date: today,
            category: .foodAndDrink, kind: .expense, status: .booked)
        let viewModel = await loadedViewModel(
            repository: StubTransactionRepository(transactions: [dollars]), now: today)

        #expect(viewModel.summary == FinancialSummary())
    }

    @Test func emptyDataGivesZeroTotals() async throws {
        let viewModel = await loadedViewModel(repository: StubTransactionRepository(transactions: []),
                                              now: try date(2026, 12, 15))

        #expect(viewModel.summary == FinancialSummary())
    }

    @Test func showsFailureWhenFetchThrows() async throws {
        let viewModel = await loadedViewModel(repository: FailingTransactionRepository(),
                                              now: try date(2026, 12, 15))

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed")
            return
        }
    }
    
    private func expense(_ merchant: String, on date: Date,
                         currency: String = "EUR") throws -> Orbit.Transaction {
        try Orbit.Transaction(amount: 10, currency: currency, merchant: merchant,
                              date: date, category: .other,
                              kind: .expense, status: .booked)
    }

    @Test func recentTransactionsAreNewestFirstAndLimitedToFour() async throws {
        let transactions = try [2, 5, 1, 4, 3].map { day in
            try expense("Day \(day)", on: date(2026, 12, day))
        }
        let viewModel = await loadedViewModel(
            repository: StubTransactionRepository(transactions: transactions),
            now: try date(2026, 12, 15))

        #expect(viewModel.recentTransactions.map(\.merchant)
                == ["Day 5", "Day 4", "Day 3", "Day 2"])
    }

    @Test func recentTransactionsUseMonthAndCurrencyFilter() async throws {
        let today = try date(2026, 12, 15)
        let transactions = try [
            expense("Included", on: today),
            expense("Last month", on: date(2026, 11, 30)),
            expense("Dollars", on: today, currency: "USD")
        ]
        let viewModel = await loadedViewModel(
            repository: StubTransactionRepository(transactions: transactions), now: today)

        #expect(viewModel.recentTransactions.map(\.merchant) == ["Included"])
        #expect(viewModel.summary?.expenses == 10)
    }

    @Test func emptyDataGivesNoRecentTransactions() async throws {
        let viewModel = await loadedViewModel(
            repository: StubTransactionRepository(transactions: []),
            now: try date(2026, 12, 15))

        #expect(viewModel.recentTransactions.isEmpty)
    }
}


