//
//  ContentView.swift
//  Orbit
//
//  Created by Fabio on 24/12/2026.
//

import SwiftUI

struct RootView: View {
    let repository: any TransactionRepository
    
    @State private var isShowingSplash = true
    
    var body: some View {
        ZStack {
            if isShowingSplash {
                SplashView()
            } else {
                MainTabView(repository: repository)
            }
        }
        .preferredColorScheme(.dark)
        .task {
            try? await Task.sleep(for : .seconds(1.5)) // placeholder 
            withAnimation {
                isShowingSplash = false
            }
        }
    }
}

private struct MainTabView: View {
    let repository: any TransactionRepository
    
    var body: some View {
        TabView {
            Tab("Overview", systemImage: "house") {
                DashboardView(viewModel: DashboardViewModel(repository: repository))
            }
            Tab("Transactions", systemImage: "arrow.left.arrow.right") {
                TransactionsView(viewModel: TransactionsViewModel(repository: repository))
            }
            Tab("Insights", systemImage: "chart.pie") {
                InsightsView()
            }
            Tab("Accounts", systemImage: "wallet.bifold") {
                AccountsView()
            }
        }
        .tint(.orbitAccent)
    }
}

#Preview {
    RootView(repository: MockTransactionRepository())
}
