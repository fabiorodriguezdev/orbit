//
//  DashboardView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct DashboardView: View {
    @State private var viewModel: DashboardViewModel

    private enum Layout {
        static let sectionSpacing: CGFloat = 32
        static let contentSpacing: CGFloat = 16
        static let horizontalPadding: CGFloat = 20
        static let verticalPadding: CGFloat = 8
    }

    init(viewModel: DashboardViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.orbitBackground)
                .navigationTitle("Overview")
        }
        .task {
            await viewModel.load()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()

        case .loaded:
            if let summary = viewModel.summary {
                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                        VStack(alignment: .leading, spacing: Layout.contentSpacing) {
                            Text(viewModel.period, format: .dateTime.month(.wide).year())
                                .font(.subheadline)
                                .foregroundStyle(Color.orbitTextSecondary)

                            FinancialSummaryCard(income: summary.income,
                                                 expenses: summary.expenses,
                                                 netCashFlow: summary.netCashFlow,
                                                 currency: viewModel.currency)
                            
                            SpendingBreakdownCard(spending: viewModel.spendingBreakdown,
                                                  currency: viewModel.currency)
                        }

                        RecentTransactionsSection(transactions: viewModel.recentTransactions)
                    }
                    .padding(.horizontal, Layout.horizontalPadding)
                    .padding(.vertical, Layout.verticalPadding)
                }
            }

        case .failed(let message):
            ContentUnavailableView {
                Label(message, systemImage: "exclamationmark.triangle")
            } actions: {
                Button("Try again") {
                    Task { await viewModel.load() }
                }
            }
        }
    }
}

#Preview {
    DashboardView(viewModel: DashboardViewModel(repository: MockTransactionRepository()))
        .preferredColorScheme(.dark)
}
