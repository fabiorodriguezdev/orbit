//
//  TransactionCategory.swift
//  Orbit
//
//  Created by Fabio on 26/12/2026.
//

nonisolated enum TransactionCategory: CaseIterable, Hashable, Sendable {
    case groceries
    case foodAndDrink
    case transport
    case shopping
    case bills
    case entertainment
    case subscriptions
    case salary
    case other
}
