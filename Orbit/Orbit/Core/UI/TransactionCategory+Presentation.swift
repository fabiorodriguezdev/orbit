//
//  TransactionCategory+Presentation.swift
//  Orbit
//
//  Created by Fabio on 27/12/2026.
//

import Foundation
import SwiftUI
extension TransactionCategory {
    var title: LocalizedStringKey {
        switch self {
        case .groceries: "Groceries"
        case .foodAndDrink: "Food & Drink"
        case .transport: "Transport"
        case .shopping: "Shopping"
        case .bills: "Bills"
        case .entertainment: "Entertainment"
        case .subscriptions: "Subscriptions"
        case .salary: "Salary"
        case .other: "Other"
        }
    }

    var symbolName: String {
        switch self {
        case .groceries: "basket"
        case .foodAndDrink: "cup.and.saucer"
        case .transport: "car"
        case .shopping: "bag"
        case .bills: "doc.text"
        case .entertainment: "film"
        case .subscriptions: "arrow.trianglehead.clockwise"
        case .salary: "banknote"
        case .other: "ellipsis"
        }
    }
    
    var color: Color {
        switch self {
        case .groceries: .orbitAccent
        case .foodAndDrink: .orbitDeepIndigo
        case .transport: .orbitPrimary
        case .shopping: .orbitIndigo
        case .bills: .orbitViolet
        case .entertainment: .orbitOrchid
        case .subscriptions: .orbitLavender
        case .salary: .orbitSlate
        case .other: .orbitSlate
        }
    }
}

