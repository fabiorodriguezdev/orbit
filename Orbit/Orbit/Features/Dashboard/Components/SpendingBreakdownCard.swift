//
//  SpendingBreakdownCard.swift
//  Orbit
//
//  Created by Fabio on 28/12/2026.
//

import SwiftUI

struct SpendingBreakdownCard: View {
    let spending: [CategorySpending]
    let currency: String

    private enum Layout {
        static let spacing: CGFloat = 12
        static let padding: CGFloat = 20
        static let cornerRadius: CGFloat = 20
        static let barHeight: CGFloat = 8
        static let segmentSpacing: CGFloat = 3
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.spacing) {
            Text("Top spending")
                .font(.headline)
                .foregroundStyle(Color.orbitTextPrimary)
                .accessibilityAddTraits(.isHeader)

            // The list arrives sorted, so the first item is the top category
            if let top = spending.first {
                topCategory(top)
                distributionBar
                Text("Across ^[\(spending.count) category](inflect: true)")
                    .font(.caption)
                    .foregroundStyle(Color.orbitTextSecondary)
            } else {
                Text("No spending this month")
                    .font(.subheadline)
                    .foregroundStyle(Color.orbitTextSecondary)
            }
        }
        .padding(Layout.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orbitSurface, in: .rect(cornerRadius: Layout.cornerRadius))
    }

    private func topCategory(_ top: CategorySpending) -> some View {
        let name = Text(top.category.title)
            .font(.subheadline)
            .foregroundStyle(Color.orbitTextSecondary)
        let amount = Text(top.amount, format: .currency(code: currency))
            .font(.subheadline.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(Color.orbitTextPrimary)

        return ViewThatFits(in: .horizontal) {
            HStack {
                name
                Spacer()
                amount
            }
            VStack(alignment: .leading) {
                name
                amount
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var distributionBar: some View {
        let total = spending.reduce(Decimal.zero) { $0 + $1.amount }

        return GeometryReader { geometry in
            let gaps = Layout.segmentSpacing * CGFloat(spending.count - 1)
            let available = max(geometry.size.width - gaps, 0)

            HStack(spacing: Layout.segmentSpacing) {
                ForEach(spending) { item in
                    Capsule()
                        .fill(item.category.color)
                        .frame(width: available * fraction(of: item.amount, in: total))
                }
            }
        }
        .frame(height: Layout.barHeight)
        // VoiceOver reads each category and amount instead of coloured shapes
        .accessibilityRepresentation {
            VStack {
                ForEach(spending) { item in
                    LabeledContent {
                        Text(item.amount, format: .currency(code: currency))
                    } label: {
                        Text(item.category.title)
                    }
                }
            }
        }
    }

    /// Converts to floating point only for layout, never for money.
    private func fraction(of amount: Decimal, in total: Decimal) -> CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(NSDecimalNumber(decimal: amount / total).doubleValue)
    }
}

#Preview("Spending") {
    SpendingBreakdownCard(
        spending: [
            CategorySpending(category: .transport, amount: 55),
            CategorySpending(category: .groceries, amount: Decimal(4_680) / 100),
            CategorySpending(category: .shopping, amount: Decimal(2_499) / 100)
        ],
        currency: "EUR")
        .padding(20)
        .background(Color.orbitBackground)
        .preferredColorScheme(.dark)
}

#Preview("Empty") {
    SpendingBreakdownCard(spending: [], currency: "EUR")
        .padding(20)
        .background(Color.orbitBackground)
        .preferredColorScheme(.dark)
}
