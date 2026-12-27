//
//  RecentTransactionsSection.swift
//  Orbit
//
//  Created by Fabio on 27/12/2026.
//

import SwiftUI

struct RecentTransactionsSection: View {
    let transactions: [Transaction]

    private enum Layout {
        static let titleSpacing: CGFloat = 16
        static let rowSpacing: CGFloat = 20
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.titleSpacing) {
            Text("Recent transactions")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.orbitTextPrimary)
                .accessibilityAddTraits(.isHeader)

            if transactions.isEmpty {
                Text("No transactions this month")
                    .font(.subheadline)
                    .foregroundStyle(Color.orbitTextSecondary)
            } else {
                VStack(spacing: Layout.rowSpacing) {
                    ForEach(transactions) { transaction in
                        TransactionRow(transaction: transaction)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("Empty") {
    RecentTransactionsSection(transactions: [])
        .padding(20)
        .background(Color.orbitBackground)
        .preferredColorScheme(.dark)
}
