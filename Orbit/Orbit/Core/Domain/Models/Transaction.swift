//
//  Transaction.swift
//  Orbit
//
//  Created by Fabio on 26/12/2026.
//

import Foundation

nonisolated struct Transaction: Identifiable, Hashable, Sendable {
    let id: UUID
    ///Always greater than zero. 'kind' handles direction
    let amount: Decimal
    let currency: String
    let merchant: String
    let date: Date
    let category: TransactionCategory
    let kind: Kind
    var status: Status
    
    init(id: UUID = UUID(), amount: Decimal, currency: String, merchant: String, date: Date, category: TransactionCategory, kind: Kind, status: Status
    ) throws {
        guard !amount.isNaN, amount > 0 else { throw
            ValidationError.nonPositiveAmount
        }
        self.id = id
        self.amount = amount
        self.currency = currency
        self.merchant = merchant
        self.date = date
        self.category = category
        self.kind = kind
        self.status = status
    }
}

extension Transaction {
    nonisolated enum Kind: Hashable, Sendable {
        case income, expense
    }
    
    nonisolated enum Status: Hashable, Sendable {
        case pending, booked
    }
    
    nonisolated enum ValidationError: Error {
        case nonPositiveAmount
    }
}
