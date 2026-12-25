//
//  AccountsView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct AccountsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label {
                    Text("Accounts")
                } icon: {
                    Image(systemName: "wallet.bifold")
                        .foregroundStyle(Color.orbitAccent)
                }
            } description: {
                Text("Coming Soon")
            }
            .background(Color.orbitBackground)
            .navigationTitle("Accounts")
        }
    }
}

#Preview {
    AccountsView()
        .preferredColorScheme(.dark)
}
