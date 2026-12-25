//
//  DashboardView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct DashboardView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label {
                    Text("Overview")
                } icon: {
                    Image(systemName: "house")
                        .foregroundStyle(Color.orbitAccent)
                }
            } description: {
                Text("Coming Soon")
            }
            .background(Color.orbitBackground)
            .navigationTitle("Overview")
        }
    }
}

#Preview {
    DashboardView()
        .preferredColorScheme(.dark)
}
