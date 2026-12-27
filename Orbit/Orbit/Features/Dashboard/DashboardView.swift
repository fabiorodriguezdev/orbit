//
//  DashboardView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct DashboardView: View {
    @State private var viewModel: DashboardViewModel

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

        case .loaded(let transactions):
            if transactions.isEmpty {
                ContentUnavailableView("No transactions", systemImage: "tray")
            } else {
                List {
                    Section("\(transactions.count) transactions") {
                        ForEach(transactions) { transaction in
                            Text(transaction.merchant)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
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

