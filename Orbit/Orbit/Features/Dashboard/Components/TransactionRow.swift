//
//  TransactionRow.swift
//  Orbit
//
//  Created by Fabio on 27/12/2026.
//

import SwiftUI

struct TransactionRow: View {
    let transaction: Transaction

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private enum Layout {
        static let spacing: CGFloat = 12
        static let textSpacing: CGFloat = 4
        static let iconSize: CGFloat = 44
        static let iconCornerRadius: CGFloat = 12
        static let iconBackgroundOpacity = 0.15
    }

    private var signedAmount: Decimal {
        switch transaction.kind {
        case .income: transaction.amount
        case .expense: -transaction.amount
        }
    }

    var body: some View {
        HStack(spacing: Layout.spacing) {
            Image(systemName: transaction.category.symbolName)
                .foregroundStyle(Color.orbitAccent)
                .frame(width: Layout.iconSize, height: Layout.iconSize)
                .background(Color.orbitAccent.opacity(Layout.iconBackgroundOpacity),
                            in: .rect(cornerRadius: Layout.iconCornerRadius))
                .accessibilityHidden(true)

            // At accessibility sizes the amount moves below the merchant
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Layout.textSpacing) {
                    details
                    amount(alignment: .leading)
                }
                Spacer(minLength: 0)
            } else {
                details
                Spacer(minLength: Layout.spacing)
                amount(alignment: .trailing)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Layout.textSpacing) {
            Text(transaction.merchant)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.orbitTextPrimary)
            Text(transaction.category.title)
                .font(.caption)
                .foregroundStyle(Color.orbitTextSecondary)
        }
    }

    private func amount(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: Layout.textSpacing) {
            Text(signedAmount, format: .currency(code: transaction.currency)
                .sign(strategy: .always()))
                .font(.subheadline.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(transaction.kind == .income
                                 ? Color.orbitIncome : Color.orbitTextPrimary)

            if transaction.status == .pending {
                Text("Pending")
                    .font(.caption)
                    .foregroundStyle(Color.orbitPending)
            }
        }
    }
}
