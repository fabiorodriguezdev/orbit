//
//  FinancialSummaryCard.swift
//  Orbit
//
//  Created by Fabio on 27/12/2026.
//
import SwiftUI

struct FinancialSummaryCard: View {
    let income: Decimal
    let expenses: Decimal
    let netCashFlow: Decimal
    let currency: String

    private enum Layout {
        static let sectionSpacing: CGFloat = 24
        static let labelSpacing: CGFloat = 4
        static let amountSpacing: CGFloat = 16
        static let padding: CGFloat = 20
        static let cornerRadius: CGFloat = 20
        static let minimumScale: CGFloat = 0.5
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
            VStack(alignment: .leading, spacing: Layout.labelSpacing) {
                Text("Net cash flow")
                    .font(.subheadline)
                    .foregroundStyle(Color.orbitTextSecondary)
                Text(netCashFlow, format: .currency(code: currency))
                    .font(.largeTitle.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color.orbitTextPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(Layout.minimumScale)
            }
            .accessibilityElement(children: .combine)

            // Responsive
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: Layout.amountSpacing) {
                    incomeAmount.frame(maxWidth: .infinity, alignment: .leading)
                    expensesAmount.frame(maxWidth: .infinity, alignment: .leading)
                }
                VStack(alignment: .leading, spacing: Layout.amountSpacing) {
                    incomeAmount
                    expensesAmount
                }
            }
        }
        .padding(Layout.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orbitSurface, in: .rect(cornerRadius: Layout.cornerRadius))
    }

    private var incomeAmount: some View {
        SummaryAmount(title: "Income", amount: income,
                      currency: currency, color: .orbitIncome)
    }

    private var expensesAmount: some View {
        SummaryAmount(title: "Expenses", amount: expenses,
                      currency: currency, color: .orbitExpense)
    }
}

private struct SummaryAmount: View {
    let title: LocalizedStringKey
    let amount: Decimal
    let currency: String
    let color: Color

    private enum Layout {
        static let labelSpacing: CGFloat = 4
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.labelSpacing) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Color.orbitTextSecondary)
            Text(amount, format: .currency(code: currency))
                .font(.title3.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(color)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    FinancialSummaryCard(income: 2500,
                         expenses: Decimal(14_128) / 100,
                         netCashFlow: Decimal(235_872) / 100,
                         currency: "EUR")
        .padding(20)
        .background(Color.orbitBackground)
        .preferredColorScheme(.dark)
}

