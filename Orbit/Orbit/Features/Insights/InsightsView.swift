//
//  InsightsView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct InsightsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label {
                    Text ("Insights")
                } icon: {
                    Image(systemName: "chart.pie")
                        .foregroundStyle(Color.orbitAccent)
                }
            } description: {
                Text ("Coming Soon")
            }
            .background(Color.orbitBackground)
            .navigationTitle("Insights")
        }
    }
}

#Preview {
    InsightsView()
        .preferredColorScheme(.dark)
}
