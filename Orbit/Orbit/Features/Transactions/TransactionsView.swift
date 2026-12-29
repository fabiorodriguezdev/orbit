//
//  TransactionsView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct TransactionsView: View {
    @State private var viewModel: TransactionsViewModel

    private enum Layout {
        static let rowSpacing: CGFloat = 20
        static let horizontalPadding: CGFloat = 20
        static let verticalPadding: CGFloat = 8
    }

    init(viewModel: TransactionsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.orbitBackground)
                .navigationTitle("Transactions")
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

        case .loaded(let transactions):
            if transactions.isEmpty {
                ContentUnavailableView("No transactions", systemImage: "tray")
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Layout.rowSpacing) {
                        ForEach(transactions) { transaction in
                            TransactionRow(transaction: transaction)
                        }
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
    TransactionsView(viewModel: TransactionsViewModel(repository: MockTransactionRepository()))
        .preferredColorScheme(.dark)
}
