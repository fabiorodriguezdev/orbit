//
//  TransactionsView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct TransactionsView: View {
    @State private var viewModel: TransactionsViewModel

    private static let searchDebounce = Duration.milliseconds(200)

    private enum Layout {
        static let rowSpacing: CGFloat = 20
        static let sectionSpacing: CGFloat = 24
        static let headerSpacing: CGFloat = 12
        static let horizontalPadding: CGFloat = 20
        static let verticalPadding: CGFloat = 8
    }

    init(viewModel: TransactionsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.orbitBackground)
                .navigationTitle("Transactions")
                .searchable(text: $viewModel.searchText,
                            placement: .navigationBarDrawer(displayMode: .always),
                            prompt: "Search merchants")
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

        case .loaded(let allSections):
            if allSections.isEmpty {
                ContentUnavailableView("No transactions", systemImage: "tray")
            } else {
                history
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

    private var history: some View {
        // A stable container, so the search task survives content changes
        ZStack {
            if let sections = viewModel.visibleSections {
                if sections.isEmpty {
                    ContentUnavailableView.search(text: viewModel.normalizedQuery)
                } else {
                    transactionList(sections)
                }
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task(id: viewModel.normalizedQuery) {
            await debouncedSearch()
        }
    }

    private func debouncedSearch() async {
        let query = viewModel.normalizedQuery
        guard !query.isEmpty else { return }

        do {
            try await Task.sleep(for: Self.searchDebounce)
        } catch {
            return // A newer query cancelled this one
        }
        await viewModel.search(for: query)
    }

    private func transactionList(_ sections: [TransactionSection]) -> some View {
        ScrollView {
            // Spacing is set per item, so headers and rows stay lazy
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(sections) { section in
                    Section {
                        ForEach(section.transactions) { transaction in
                            TransactionRow(transaction: transaction)
                                .padding(.bottom,
                                         transaction.id == section.transactions.last?.id
                                         ? 0 : Layout.rowSpacing)
                        }
                    } header: {
                        header(for: section.date)
                            .padding(.top,
                                     section.id == sections.first?.id
                                     ? 0 : Layout.sectionSpacing)
                            .padding(.bottom, Layout.headerSpacing)
                    }
                }
            }
            .padding(.horizontal, Layout.horizontalPadding)
            .padding(.vertical, Layout.verticalPadding)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func header(for date: Date) -> some View {
        // Same calendar and time zone as the grouping
        Text(date, format: Date.FormatStyle(date: .long,
                                            time: .omitted,
                                            calendar: viewModel.calendar,
                                            timeZone: viewModel.calendar.timeZone))
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Color.orbitTextSecondary)
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview {
    TransactionsView(viewModel: TransactionsViewModel(repository: MockTransactionRepository()))
        .preferredColorScheme(.dark)
}
