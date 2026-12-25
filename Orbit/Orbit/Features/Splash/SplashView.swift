//
//  SplashView.swift
//  Orbit
//
//  Created by Fabio on 25/12/2026.
//

import SwiftUI

struct SplashView: View {
    private enum Layout {
        static let titleSpacing: CGFloat = 28
        static let taglineSpacing: CGFloat = 20
        static let tracking: CGFloat = 10
        static let horizontalPadding: CGFloat = 32
        static let bottomPadding: CGFloat = 24
    }
    
    @ScaledMetric private var logoSize: CGFloat = 100
    
    private var version: String? {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }
    
    var body: some View {
        ZStack {
            Color.orbitBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                Image(.orbitLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: logoSize, height: logoSize)
                    .foregroundStyle(Color.orbitAccent)
                    .accessibilityHidden(true)
                
                Text(verbatim: "ORBIT") // branding never translate
                    .font(.largeTitle.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .padding(.top, Layout.titleSpacing)
                    .tracking(5)
                
                Text("Your finances. In perspective.") // String key in the future
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.orbitAccent)
                    .padding(.top, Layout.taglineSpacing)
                
            }
            .padding(.horizontal, Layout.horizontalPadding)
        }
        .overlay(alignment: .bottom) {
            if let version {
                Text(verbatim: "v\(version)")
                    .foregroundStyle(.secondary)
                    .padding(.bottom, Layout.bottomPadding)
            }
        }
    }
}

#Preview {
    SplashView()
        .preferredColorScheme(.dark)
}
