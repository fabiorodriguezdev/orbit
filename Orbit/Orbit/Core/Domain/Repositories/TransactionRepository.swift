//
//  TransactionRepository.swift
//  Orbit
//
//  Created by Fabio on 26/12/2026.
//

nonisolated protocol TransactionRepository: Sendable {
    func fetchTransactions() async throws -> [Transaction]
}
