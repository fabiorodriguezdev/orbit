import Foundation
import Testing
@testable import Orbit

struct MockTransactionRepositoryTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        let components = DateComponents(year: year, month: month, day: day, hour: 12)
        return try #require(calendar.date(from: components))
    }

    private func dates(referenceDate: Date) async throws -> [String: Date] {
        let repository = MockTransactionRepository(referenceDate: referenceDate,
                                                   calendar: calendar)
        let transactions = try await repository.fetchTransactions()
        return Dictionary(uniqueKeysWithValues: transactions.map { ($0.merchant, $0.date) })
    }

    @Test func transactionsStayInCurrentMonth() async throws {
        let reference = try date(2027, 1, 2)

        let result = try await dates(referenceDate: reference)

        #expect(result.count == 6)
        #expect(result.values.allSatisfy {
            calendar.isDate($0, equalTo: reference, toGranularity: .month)
        })
    }

    @Test func transactionsStayInCurrentMonthOnFirstDay() async throws {
        let reference = try date(2027, 1, 1)

        let result = try await dates(referenceDate: reference)

        #expect(result.count == 6)
        #expect(result.values.allSatisfy { calendar.isDate($0, inSameDayAs: reference) })
    }

    @Test func transactionsPreserveRelativeDatesMidMonth() async throws {
        let result = try await dates(referenceDate: date(2027, 1, 15))

        let expected = try [
            "Coffee shop": date(2027, 1, 15),
            "Amazon": date(2027, 1, 15),
            "Mercadona": date(2027, 1, 14),
            "Repsol": date(2027, 1, 13),
            "Spotify": date(2027, 1, 11),
            "Monthly salary": date(2027, 1, 9)
        ]
        #expect(result == expected)
    }

    @Test func transactionsAreNotDatedInTheFuture() async throws {
        let reference = try date(2027, 1, 2)

        let result = try await dates(referenceDate: reference)

        #expect(result.values.allSatisfy { $0 <= reference })
    }
}
