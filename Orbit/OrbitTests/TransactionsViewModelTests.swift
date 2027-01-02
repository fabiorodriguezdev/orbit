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

private actor CountingTransactionRepository: TransactionRepository {
    private(set) var fetchCount = 0

    func fetchTransactions() async throws -> [Orbit.Transaction] {
        fetchCount += 1
        return []
    }
}

@MainActor
struct TransactionsViewModelTests {
    private func calendar(_ zone: String = "UTC") throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: zone))
        return calendar
    }

    private func date(_ month: Int, _ day: Int, _ hour: Int = 12, _ minute: Int = 0,
                      year: Int = 2026, zone: String = "UTC") throws -> Date {
        let components = DateComponents(year: year, month: month, day: day,
                                        hour: hour, minute: minute)
        return try #require(try calendar(zone).date(from: components))
    }

    private func transaction(on date: Date, currency: String = "EUR",
                             merchant: String = "Test",
                             id: UUID = UUID()) throws -> Orbit.Transaction {
        try Orbit.Transaction(id: id, amount: 10, currency: currency, merchant: merchant,
                              date: date, category: .other,
                              kind: .expense, status: .booked)
    }

    private func load(_ transactions: [Orbit.Transaction],
                      zone: String = "UTC") async throws -> [TransactionSection] {
        let viewModel = TransactionsViewModel(
            repository: StubTransactionRepository(transactions: transactions),
            calendar: try calendar(zone))
        await viewModel.load()

        var loaded: [TransactionSection]?
        if case .loaded(let sections) = viewModel.state { loaded = sections }
        return try #require(loaded)
    }

    @Test func groupsTransactionsFromSameDay() async throws {
        let input = try [transaction(on: date(12, 29, 9)),
                         transaction(on: date(12, 29, 18))]

        let sections = try await load(input)

        #expect(sections.count == 1)
        #expect(sections.first?.transactions.count == 2)
    }

    @Test func sortsSectionsNewestFirst() async throws {
        let input = try [27, 29, 25].map { try transaction(on: date(12, $0)) }

        let sections = try await load(input)

        #expect(try sections.map(\.date) == [date(12, 29, 0), date(12, 27, 0),
                                             date(12, 25, 0)])
    }

    @Test func sortsTransactionsWithinSection() async throws {
        let input = try [9, 18, 12].map { try transaction(on: date(12, 29, $0)) }

        let sections = try await load(input)

        #expect(sections.first?.transactions == [input[1], input[2], input[0]])
    }

    @Test func equalDatesHaveDeterministicOrder() async throws {
        let day = try date(12, 29)
        let first = try transaction(
            on: day, id: #require(UUID(uuidString: "00000000-0000-0000-0000-000000000001")))
        let second = try transaction(
            on: day, id: #require(UUID(uuidString: "00000000-0000-0000-0000-000000000002")))

        let sections = try await load([second, first])

        #expect(sections.first?.transactions == [first, second])
    }

    @Test func groupsTransactionsAcrossMidnight() async throws {
        let input = try [transaction(on: date(12, 28, 23, 59)),
                         transaction(on: date(12, 29, 0, 1))]

        let sections = try await load(input)

        #expect(sections.count == 2)
    }

    @Test func respectsCalendarTimeZone() async throws {
        let input = try [transaction(on: date(12, 28, 23, 30)),
                         transaction(on: date(12, 29, 10))]

        let utc = try await load(input)
        let madrid = try await load(input, zone: "Europe/Madrid")

        #expect(utc.count == 2)
        #expect(madrid.count == 1)
    }

    @Test func respectsDaylightSavingTime() async throws {
        // Clocks go forward in Madrid on 28 March 2027
        let zone = "Europe/Madrid"
        let input = try [
            transaction(on: date(3, 28, 0, 30, year: 2027, zone: zone)),
            transaction(on: date(3, 28, 23, 30, year: 2027, zone: zone)),
            transaction(on: date(3, 29, 0, 30, year: 2027, zone: zone))
        ]

        let sections = try await load(input, zone: zone)

        try #require(sections.count == 2)
        #expect(sections[0].date.timeIntervalSince(sections[1].date) == 23 * 3600)
        #expect(sections[1].transactions.count == 2)
    }

    @Test func keepsAllCurrenciesAndMonths() async throws {
        let input = try [transaction(on: date(12, 29)),
                         transaction(on: date(12, 28), currency: "USD"),
                         transaction(on: date(9, 1))]

        let sections = try await load(input)

        #expect(sections.flatMap(\.transactions) == input)
    }

    @Test func emptyDataReturnsNoSections() async throws {
        let sections = try await load([])

        #expect(sections.isEmpty)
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
        // One per hour, so there are many transactions per day
        let base = try date(12, 29)
        let input = try (0..<10_000).map {
            try transaction(on: base.addingTimeInterval(TimeInterval(-$0 * 3600)))
        }
        let calendar = try calendar()

        let sections = try await load(input.shuffled())
        let result = sections.flatMap(\.transactions)

        #expect(result.count == input.count)
        #expect(Set(result.map(\.id)) == Set(input.map(\.id)))
        #expect(zip(sections, sections.dropFirst()).allSatisfy { $0.date > $1.date })
        #expect(zip(result, result.dropFirst()).allSatisfy { $0.date >= $1.date })
        #expect(sections.allSatisfy { section in
            section.transactions.allSatisfy {
                calendar.startOfDay(for: $0.date) == section.date
            }
        })
    }
}

// MARK: - Search

extension TransactionsViewModelTests {
    /// One transaction per day, the first merchant being the newest.
    private func loadedViewModel(merchants: [String]) async throws -> TransactionsViewModel {
        let transactions = try merchants.enumerated().map { index, merchant in
            try transaction(on: date(12, 29 - index), merchant: merchant)
        }
        let viewModel = TransactionsViewModel(
            repository: StubTransactionRepository(transactions: transactions),
            calendar: try calendar())
        await viewModel.load()
        return viewModel
    }

    private func search(_ text: String,
                        in viewModel: TransactionsViewModel) async throws -> [String] {
        viewModel.searchText = text
        await viewModel.search(for: viewModel.normalizedQuery)
        let sections = try #require(viewModel.visibleSections)
        return sections.flatMap(\.transactions).map(\.merchant)
    }

    @Test func searchesByMerchantName() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon", "Repsol"])

        #expect(try await search("ama", in: viewModel) == ["Amazon"])
    }

    @Test func searchIsCaseInsensitive() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Coffee shop", "Repsol"])

        #expect(try await search("COFFEE", in: viewModel) == ["Coffee shop"])
    }

    @Test func searchIsDiacriticInsensitive() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Café", "Repsol"])

        #expect(try await search("cafe", in: viewModel) == ["Café"])
    }

    @Test func searchIgnoresSurroundingWhitespace() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon", "Repsol"])

        #expect(try await search("  amazon \n", in: viewModel) == ["Amazon"])
    }

    @Test func emptyQueryReturnsFullHistory() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon", "Repsol"])
        _ = try await search("ama", in: viewModel)

        #expect(try await search("   ", in: viewModel) == ["Amazon", "Repsol"])
    }

    @Test func searchWithNoMatchesReturnsEmptySections() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon"])

        #expect(try await search("Netflix", in: viewModel).isEmpty)
    }

    @Test func searchRemovesEmptySections() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon", "Repsol", "Amazon"])
        _ = try await search("amazon", in: viewModel)

        #expect(viewModel.visibleSections?.count == 2)
    }

    @Test func searchPreservesTransactionOrder() async throws {
        let viewModel = try await loadedViewModel(
            merchants: ["Amazon Prime", "Repsol", "Amazon"])

        #expect(try await search("amazon", in: viewModel) == ["Amazon Prime", "Amazon"])
    }

    @Test func searchPreservesSectionIdentity() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Repsol", "Amazon"])
        let original = try #require(viewModel.visibleSections)
        _ = try await search("amazon", in: viewModel)

        #expect(viewModel.visibleSections?.map(\.id) == [original[1].id])
    }

    @Test func consecutiveSearchesUseFullHistory() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon", "Repsol"])
        _ = try await search("amazon", in: viewModel)

        #expect(try await search("repsol", in: viewModel) == ["Repsol"])
    }

    @Test(arguments: ["", "repsol"])
    func outdatedQueryDoesNotPublishResults(newText: String) async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon", "Repsol"])
        viewModel.searchText = newText

        await viewModel.search(for: "amazon")

        // Going back to the old query shows nothing was stored for it
        viewModel.searchText = "amazon"
        #expect(viewModel.visibleSections == nil)
    }

    @Test func cancelledSearchDoesNotPublishResults() async throws {
        let viewModel = try await loadedViewModel(merchants: ["Amazon"])
        viewModel.searchText = "amazon"

        // Both run on the main actor, so cancel() happens before the task starts
        let task = Task { await viewModel.search(for: "amazon") }
        task.cancel()
        await task.value

        #expect(viewModel.visibleSections == nil)
    }

    @Test func searchDoesNotRefetchTransactions() async throws {
        let repository = CountingTransactionRepository()
        let viewModel = TransactionsViewModel(repository: repository)
        await viewModel.load()

        viewModel.searchText = "amazon"
        await viewModel.search(for: "amazon")
        viewModel.searchText = "repsol"
        await viewModel.search(for: "repsol")

        #expect(await repository.fetchCount == 1)
    }

    @Test func searchHandlesLargeDataset() async throws {
        let base = try date(12, 29)
        let input = try (0..<10_000).map {
            try transaction(on: base.addingTimeInterval(TimeInterval(-$0 * 3600)),
                            merchant: $0.isMultiple(of: 10) ? "Amazon" : "Other")
        }
        let viewModel = TransactionsViewModel(
            repository: StubTransactionRepository(transactions: input),
            calendar: try calendar())
        await viewModel.load()
        viewModel.searchText = "amazon"

        await viewModel.search(for: "amazon")

        let result = try #require(viewModel.visibleSections).flatMap(\.transactions)
        let expected = input.filter { $0.merchant == "Amazon" }
        #expect(result.count == 1_000)
        #expect(result.map(\.id) == expected.map(\.id))
    }
}
