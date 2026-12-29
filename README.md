# Orbit

**Your finances. In perspective.**

Orbit is a native iOS personal finance app built with Swift and SwiftUI. The goal is to make it easier to understand where your money goes, with a clean interface and a codebase that is easy to maintain as the app grows.

The project is under active development and currently uses mock transaction data. No bank connection or account setup is required to try it.

## Screenshots

<p>
  <img src="docs/screenshots/overview.png" alt="Orbit Overview showing monthly cash flow, spending breakdown and recent transactions" width="270" />
  <img src="docs/screenshots/transactions.png" alt="Orbit Transactions showing transaction history with categories, amounts and pending status" width="270" />
</p>

## Features

- Monthly overview of income, expenses and net cash flow
- Spending breakdown by category
- Recent transactions and full transaction history
- Pending and booked transaction states
- Dark interface with Dynamic Type and accessibility support in key components

## Architecture

Orbit uses MVVM with a feature-based structure. Views and ViewModels are kept separate from the domain models and data sources, so persistence and networking can be introduced without coupling them directly to the UI.

```text
Orbit/
├── App/          # App entry point and dependency composition
├── Core/
│   ├── Domain/   # Models and repository interfaces
│   ├── Data/     # Repository implementations
│   └── UI/       # Shared UI components
├── Features/   # Overview, Transactions, Insights and Accounts
└── Resources/  # Assets and colors
```

The app uses `Decimal` for monetary amounts, Swift concurrency for asynchronous data loading and off-main-actor transaction sorting, and lazy rendering for transaction history. There are no third-party package dependencies.

## Testing

Unit tests use Swift Testing and cover transaction validation, financial calculations, sorting, filtering by reporting period and repository failures. Transaction history is also tested with large synthetic datasets to check ordering and data integrity.

Run the test suite in Xcode with `⌘U`.

## Getting started

- Minimum deployment target: iOS 18.0
- Development environment: Xcode 27.2 or newer, with support for Swift 6.2 compiler features
- An iPhone simulator running iOS 18.0 or later

The screenshots above were captured on iOS 27.2. Native interface elements may look different on earlier iOS versions.

```bash
git clone https://github.com/fabiorodriguezdev/orbit.git
cd orbit
open Orbit/Orbit.xcodeproj
```

Select the Orbit scheme, choose a compatible iPhone simulator and run the app (`⌘R`).

## Roadmap

- [x] App foundation and navigation
- [x] Financial overview and spending breakdown
- [x] Transaction history
- [ ] Date grouping, search, filters and transaction details
- [ ] Financial insights
- [ ] Local persistence and paginated queries
- [ ] Banking integration and secure synchronization

The roadmap is a work in progress. Banking integration and production infrastructure are not implemented yet.

## License

[MIT](LICENSE)
