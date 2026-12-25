//
//  ContentView.swift
//  Orbit
//
//  Created by Fabio on 24/12/2026.
//

import SwiftUI

struct RootView: View {
    @State private var isShowingSplash = true
    
    var body: some View {
        ZStack {
            if isShowingSplash {
                SplashView()
            } else {
                MainTabView()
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
    var body: some View {
        TabView {
            Tab("Overview", systemImage: "house") {
                DashboardView()
            }
            Tab("Transactions", systemImage: "arrow.left.arrow.right") {
                TransactionsView()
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
    RootView()
}
