//
//  TransactionsView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct TransactionsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label {
                    Text("Transactions")
                }icon: {
                    Image(systemName: "arrow.left.arrow.right")
                        .foregroundStyle(Color.orbitAccent)
                }
            } description: {
                Text("Coming Soon")
            }
            .background(Color.orbitBackground)
            .navigationTitle("Transactions")
        }
    }
}

#Preview {
    TransactionsView()
        .preferredColorScheme(.dark)
}
