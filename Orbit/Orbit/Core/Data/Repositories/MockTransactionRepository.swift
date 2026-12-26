//
//  MockTransactionRepository.swift
//  Orbit
//
//  Created by Fabio on 26/12/2026.
//

import Foundation

struct MockTransactionRepository: TransactionRepository {
    private let referenceDate: Date
    
    init(referenceDate: Date = .now) {
        self.referenceDate = referenceDate
    }
    
    private func mockID(_ idNumber: UInt8) -> UUID {
        // A UUID is 16 bytes: all zero except the last
        UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, idNumber))
    }
    
    func fetchTransactions() async throws -> [Transaction] {
        [
            try makeTransaction(idNumber: 1, cents: 250_000, merchant: "Monthly salary", category: .salary,daysAgo: 6, kind: .income),
            try makeTransaction(idNumber: 2, cents: 4_680, merchant: "Mercadona", category: .groceries, daysAgo: 1),
            try makeTransaction(idNumber: 3, cents: 350, merchant: "Coffee shop", category: .foodAndDrink,daysAgo: 0, status: .pending),
            try makeTransaction(idNumber: 4, cents: 1_099, merchant: "Spotify", category: .subscriptions, daysAgo: 4),
            try makeTransaction(idNumber: 5, cents: 5_500, merchant: "Repsol", category: .transport, daysAgo: 2),
            try makeTransaction(idNumber: 6, cents: 2_499, merchant: "Amazon", category: .shopping,daysAgo: 0, status: .pending)
        ]
    }
    
    private func makeTransaction(
        idNumber: UInt8,
        cents: Int,
        merchant: String,
        category: TransactionCategory,
        daysAgo: Int,
        kind: Transaction.Kind = .expense,
        status: Transaction.Status = .booked
    ) throws -> Transaction {
        try Transaction(
            // Fixed IDs: the same transaction keeps its identity on every fetch
            id: mockID(idNumber),
            amount: Decimal(cents) / 100,
            currency: "EUR",
            merchant: merchant,
            date: referenceDate.addingTimeInterval(TimeInterval(-daysAgo * 86_400)),
            category: category,
            kind: kind,
            status: status
            )
    }
}
    
    

