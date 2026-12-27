//
//  OrbitApp.swift
//  Orbit
//
//  Created by Fabio on 24/12/2026.
//

import SwiftUI

@main
struct OrbitApp: App {
    private let repository: any TransactionRepository = MockTransactionRepository()
    var body: some Scene {
        WindowGroup {
            RootView(repository: repository)
        }
    }
}
