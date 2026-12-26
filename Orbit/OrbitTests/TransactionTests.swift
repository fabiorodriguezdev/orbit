//
//  TransactionTests.swift
//  OrbitTests
//
//  Created by Fabio on 26/12/2026.
//

import Foundation
import Testing
@testable import Orbit

struct TransactionTests {
    private func makeTransaction(amount: Decimal) throws -> Orbit.Transaction {
        try Orbit.Transaction(
            amount: amount,
            currency: "EUR",
            merchant: "Coffee shop",
            date: .now,
            category: .foodAndDrink,
            kind: .expense,
            status: .pending
        )
        
    }
    
    @Test func acceptsPositiveAmount() throws {
        #expect(try makeTransaction(amount: 1).amount == 1)
    }
    
    @Test(arguments: [Decimal(0), Decimal(-1), Decimal.nan])
    func rejectsNonPositiveAmount(amount: Decimal) {
        #expect(throws: Orbit.Transaction.ValidationError.nonPositiveAmount)
        {
            try makeTransaction(amount: amount)
        }
    }
}
