# Finanzas LATAM — Architecture Document

**Version:** 1.0
**Last Updated:** 2026-05-04

---

## 1. System Overview

Finanzas is a personal finance manager for Latin America. It consists of:

1. **iOS App** (Swift/SwiftUI) — the user-facing client
2. **Backend API** (Python/FastAPI) — extends the existing budget-tracker backend
3. **Database** (Supabase/PostgreSQL) — shared between web and mobile
4. **AI Service** (Claude API) — transaction classification, insights, chat

```
┌──────────────────────────────────────────────────────────┐
│                     iOS App (Swift/SwiftUI)               │
│  ┌─────────┐ ┌──────────┐ ┌────────┐ ┌───────────────┐  │
│  │Dashboard│ │Transactions│ │Budget │ │  Insights/AI  │  │
│  └────┬────┘ └─────┬─────┘ └───┬───┘ └──────┬────────┘  │
│       │            │            │             │           │
│  ┌────┴────────────┴────────────┴─────────────┴────────┐ │
│  │              ViewModels (@Observable)                │ │
│  └────────────────────┬────────────────────────────────┘ │
│  ┌────────────────────┴────────────────────────────────┐ │
│  │              Use Cases (Business Logic)              │ │
│  └────────────────────┬────────────────────────────────┘ │
│  ┌────────────────────┴────────────────────────────────┐ │
│  │              Repositories (Data Layer)               │ │
│  └───────┬────────────────────────────────┬────────────┘ │
│  ┌───────┴───────┐              ┌─────────┴──────────┐  │
│  │  SwiftData    │              │  API Client         │  │
│  │  (Local DB)   │              │  (URLSession)       │  │
│  └───────────────┘              └─────────┬──────────┘  │
│                                           │              │
│  ┌──────────────────┐  ┌─────────────┐    │              │
│  │Notification      │  │Widget       │    │              │
│  │ServiceExtension  │  │Extension    │    │              │
│  └──────────────────┘  └─────────────┘    │              │
└───────────────────────────────────────────┼──────────────┘
                                            │
                    ┌───────────────────────────────────────┐
                    │        Backend (FastAPI / Python)      │
                    │  ┌──────┐ ┌────────┐ ┌────────────┐  │
                    │  │ Auth │ │ CRUD   │ │ AI Service │  │
                    │  │      │ │ Routes │ │ (Claude)   │  │
                    │  └──┬───┘ └───┬────┘ └─────┬──────┘  │
                    │     │         │             │         │
                    │  ┌──┴─────────┴─────────────┴──────┐ │
                    │  │    Supabase / PostgreSQL + RLS   │ │
                    │  └─────────────────────────────────┘  │
                    └───────────────────────────────────────┘
```

---

## 2. Project Structure

```
app-budget/
├── ARCHITECTURE_DECISION.md
├── docs/
│   ├── ARCHITECTURE.md              # This file
│   └── NOTIFICATION_ENGINE.md       # Notification capture system
│
├── Finanzas/                         # Xcode project root
│   ├── Finanzas.xcodeproj/
│   ├── Finanzas/                     # Main app target
│   │   ├── App/
│   │   │   ├── FinanzasApp.swift     # @main entry point
│   │   │   ├── AppState.swift        # Global app state
│   │   │   └── ContentView.swift     # Root navigation
│   │   │
│   │   ├── Core/
│   │   │   ├── Models/               # SwiftData @Model definitions
│   │   │   │   ├── Transaction.swift
│   │   │   │   ├── Budget.swift
│   │   │   │   ├── Account.swift
│   │   │   │   ├── Category.swift
│   │   │   │   └── Currency.swift
│   │   │   │
│   │   │   ├── Network/              # API client layer
│   │   │   │   ├── APIClient.swift    # URLSession-based HTTP client
│   │   │   │   ├── APIEndpoints.swift # Endpoint definitions
│   │   │   │   ├── APIError.swift     # Error types
│   │   │   │   └── DTOs/             # Data Transfer Objects (API responses)
│   │   │   │       ├── TransactionDTO.swift
│   │   │   │       ├── BudgetDTO.swift
│   │   │   │       └── DashboardDTO.swift
│   │   │   │
│   │   │   ├── Notifications/        # Notification parsing engine
│   │   │   │   ├── NotificationParser.swift
│   │   │   │   ├── BankPatterns/      # Regex patterns by bank
│   │   │   │   │   ├── MexicoBanks.swift
│   │   │   │   │   ├── ArgentinaBanks.swift
│   │   │   │   │   ├── ColombiaBanks.swift
│   │   │   │   │   ├── ChileBanks.swift
│   │   │   │   │   └── PeruBanks.swift
│   │   │   │   ├── TransactionExtractor.swift
│   │   │   │   └── CurrencyNormalizer.swift
│   │   │   │
│   │   │   ├── Auth/                  # Authentication
│   │   │   │   ├── AuthManager.swift  # Sign in with Apple + JWT
│   │   │   │   ├── KeychainHelper.swift
│   │   │   │   └── BiometricAuth.swift
│   │   │   │
│   │   │   ├── Persistence/          # SwiftData configuration
│   │   │   │   ├── ModelContainer+Config.swift
│   │   │   │   └── SyncEngine.swift   # Local <-> Remote sync
│   │   │   │
│   │   │   └── Services/             # Business logic / Use Cases
│   │   │       ├── TransactionService.swift
│   │   │       ├── BudgetService.swift
│   │   │       ├── InsightService.swift
│   │   │       ├── ExchangeRateService.swift
│   │   │       └── SubscriptionService.swift
│   │   │
│   │   ├── Features/                  # Feature modules (MVVM)
│   │   │   ├── Onboarding/
│   │   │   │   ├── OnboardingView.swift
│   │   │   │   ├── OnboardingViewModel.swift
│   │   │   │   ├── CountryPickerView.swift
│   │   │   │   └── ShortcutsSetupView.swift
│   │   │   │
│   │   │   ├── Dashboard/
│   │   │   │   ├── DashboardView.swift
│   │   │   │   ├── DashboardViewModel.swift
│   │   │   │   ├── SpendingChartView.swift
│   │   │   │   ├── BudgetAlertView.swift
│   │   │   │   └── RecentTransactionsView.swift
│   │   │   │
│   │   │   ├── Transactions/
│   │   │   │   ├── TransactionListView.swift
│   │   │   │   ├── TransactionListViewModel.swift
│   │   │   │   ├── TransactionDetailView.swift
│   │   │   │   ├── AddTransactionView.swift
│   │   │   │   └── TransactionFilterView.swift
│   │   │   │
│   │   │   ├── Budget/
│   │   │   │   ├── BudgetListView.swift
│   │   │   │   ├── BudgetListViewModel.swift
│   │   │   │   ├── BudgetDetailView.swift
│   │   │   │   └── BudgetProgressView.swift
│   │   │   │
│   │   │   ├── Insights/
│   │   │   │   ├── InsightsView.swift
│   │   │   │   ├── InsightsViewModel.swift
│   │   │   │   └── AIChatView.swift
│   │   │   │
│   │   │   ├── Accounts/
│   │   │   │   ├── AccountsView.swift
│   │   │   │   └── AccountsViewModel.swift
│   │   │   │
│   │   │   └── Settings/
│   │   │       ├── SettingsView.swift
│   │   │       ├── SettingsViewModel.swift
│   │   │       ├── CategoryManagementView.swift
│   │   │       └── ExportDataView.swift
│   │   │
│   │   ├── Shared/                    # Reusable UI components
│   │   │   ├── Components/
│   │   │   │   ├── CurrencyText.swift  # Locale-aware currency display
│   │   │   │   ├── CategoryIcon.swift
│   │   │   │   ├── LoadingView.swift
│   │   │   │   └── EmptyStateView.swift
│   │   │   ├── Extensions/
│   │   │   │   ├── Decimal+Currency.swift
│   │   │   │   ├── Date+Formatting.swift
│   │   │   │   └── Color+Theme.swift
│   │   │   └── Theme/
│   │   │       ├── AppTheme.swift
│   │   │       └── AppColors.swift
│   │   │
│   │   ├── Localization/
│   │   │   ├── es-MX.lproj/Localizable.strings
│   │   │   ├── es-AR.lproj/Localizable.strings
│   │   │   ├── es-CO.lproj/Localizable.strings
│   │   │   ├── es-CL.lproj/Localizable.strings
│   │   │   ├── es-PE.lproj/Localizable.strings
│   │   │   └── en.lproj/Localizable.strings
│   │   │
│   │   └── Resources/
│   │       ├── Assets.xcassets/
│   │       └── Info.plist
│   │
│   ├── NotificationServiceExtension/   # Separate target
│   │   ├── NotificationService.swift
│   │   └── Info.plist
│   │
│   ├── ShareExtension/                 # Separate target
│   │   ├── ShareViewController.swift
│   │   └── Info.plist
│   │
│   ├── WidgetExtension/                # Separate target
│   │   ├── FinanzasWidget.swift
│   │   ├── DailySpendWidget.swift
│   │   └── Info.plist
│   │
│   └── FinanzasIntents/                # App Intents for Shortcuts
│       ├── AddTransactionIntent.swift
│       ├── ParseNotificationIntent.swift
│       └── GetBalanceIntent.swift
│
├── backend/                            # Extended FastAPI backend
│   ├── main.py                         # (extends budget-tracker)
│   ├── auth.py                         # + Sign in with Apple
│   ├── models.py                       # + LATAM currencies, banks
│   ├── routers/
│   │   ├── transactions.py             # + parse-notification endpoint
│   │   ├── budgets.py
│   │   ├── dashboard.py
│   │   ├── insights.py                 # NEW: AI-powered insights
│   │   └── subscriptions.py            # NEW: App Store receipt verification
│   ├── services/
│   │   ├── notification_parser.py      # NEW: Parse bank notification text
│   │   ├── ai_classifier.py            # NEW: Claude-based categorization
│   │   ├── exchange_rate.py
│   │   └── belvo_client.py             # NEW: Open Banking integration
│   ├── requirements.txt
│   ├── Dockerfile
│   └── .env.example
│
└── scripts/
    ├── seed_test_data.py               # Generate test transactions
    └── test_notification_parser.py     # Test parser with real bank strings
```

---

## 3. Architecture Pattern: Clean Architecture + MVVM

### Layer Responsibilities

```
┌─────────────────────────────────────────┐
│              View (SwiftUI)             │  Declarative UI, no business logic
│  - Binds to ViewModel via @Observable   │
│  - Handles user interaction             │
└──────────────────┬──────────────────────┘
                   │ observes
┌──────────────────┴──────────────────────┐
│           ViewModel (@Observable)       │  Presentation logic, state
│  - Transforms data for display          │
│  - Calls Use Cases / Services           │
│  - Manages loading/error states         │
└──────────────────┬──────────────────────┘
                   │ calls
┌──────────────────┴──────────────────────┐
│          Services / Use Cases           │  Business logic (pure)
│  - TransactionService                   │
│  - BudgetService                        │
│  - NotificationParser                   │
│  - InsightService                       │
└──────────────────┬──────────────────────┘
                   │ uses
┌──────────────────┴──────────────────────┐
│            Repository Layer             │  Data abstraction
│  - Decides: local (SwiftData) or        │
│    remote (API) data source             │
│  - Handles caching and sync             │
└─────────┬───────────────┬───────────────┘
          │               │
┌─────────┴──────┐ ┌─────┴──────────────┐
│   SwiftData    │ │   APIClient        │
│   (Local DB)   │ │   (URLSession)     │
└────────────────┘ └────────────────────┘
```

### Data Flow Example: Adding a Transaction from Notification

```
1. User sets up Siri Shortcut automation
2. Bank sends push notification → iOS Shortcuts triggers
3. Shortcut calls ParseNotificationIntent (App Intent)
4. ParseNotificationIntent → NotificationParser.parse(text)
5. Parser extracts: amount, currency, merchant, bank
6. If confidence < 0.8 → send to backend for Claude classification
7. TransactionService.create(parsedTransaction)
8. Repository saves to SwiftData (local) + POST /api/transactions (remote)
9. Dashboard ViewModel observes SwiftData changes → UI updates
10. Widget timeline reloads → home screen widget updates
```

---

## 4. Tech Stack

### iOS App

| Component | Technology | Justification |
|-----------|-----------|---------------|
| UI Framework | SwiftUI | Apple's declarative UI, iOS 17+ features |
| Language | Swift 5.9+ | `@Observable` macro, modern concurrency |
| Local DB | SwiftData | Native persistence, `@Model`/`@Query` |
| Networking | URLSession + async/await | No third-party dependency needed |
| Auth | AuthenticationServices | Sign in with Apple (ASAuthorizationController) |
| Biometrics | LocalAuthentication | Face ID / Touch ID |
| Secure storage | Keychain Services | Token storage (never UserDefaults) |
| Charts | Swift Charts | Native charting framework (iOS 16+) |
| Widgets | WidgetKit | Home screen widgets |
| Shortcuts | App Intents | Siri Shortcuts integration |
| Subscriptions | StoreKit 2 | In-app purchases and subscriptions |
| Localization | String Catalogs (.xcstrings) | iOS 17 modern localization |
| Testing | XCTest + Swift Testing | Unit + UI tests |

### Backend (extends budget-tracker)

| Component | Technology | Status |
|-----------|-----------|--------|
| Framework | FastAPI (Python) | Existing |
| ORM | SQLModel | Existing |
| Database | Supabase/PostgreSQL | Existing |
| Auth | JWT + Google OAuth | Existing (+ add Apple) |
| AI | Claude API (Anthropic) | Existing (extend usage) |
| Email sync | Gmail API | Existing |
| Exchange rates | open.er-api.com | Existing |
| Open Banking | Belvo API | New |
| Receipt validation | App Store Server API | New |

---

## 5. Data Models

### SwiftData Models (iOS)

```swift
@Model
final class Transaction {
    var id: UUID
    var remoteId: Int?                // ID from backend
    var amount: Decimal
    var currency: SupportedCurrency
    var amountUSD: Decimal?           // Normalized
    var description_: String          // Merchant/description
    var category: TransactionCategory
    var bank: String?
    var transactionType: TransactionType  // expense, income, transfer
    var source: TransactionSource     // manual, notification, email_sync, bank_sync
    var rawNotificationText: String?
    var parseConfidence: Float?
    var date: Date
    var createdAt: Date
    var isSynced: Bool                // Sync state with backend
    var account: Account?

    @Relationship(inverse: \Account.transactions)
    var account: Account?
}

@Model
final class Budget {
    var id: UUID
    var remoteId: Int?
    var category: TransactionCategory
    var monthlyLimit: Decimal
    var currency: SupportedCurrency
    var month: Int
    var year: Int
    var isSynced: Bool
}

@Model
final class Account {
    var id: UUID
    var name: String                  // "BBVA Débito", "Efectivo"
    var bank: String?
    var accountType: AccountType      // debit, credit, cash, investment
    var currency: SupportedCurrency
    var initialBalance: Decimal
    var transactions: [Transaction]
}

// Enums (RawRepresentable for SwiftData)

enum SupportedCurrency: String, Codable, CaseIterable {
    case MXN, ARS, COP, CLP, PEN, USD, BRL
}

enum TransactionCategory: String, Codable, CaseIterable {
    case groceries, transport, restaurants, entertainment
    case utilities, transfer, salary, shopping
    case health, education, housing, savings, other
    // Custom categories stored separately
}

enum TransactionType: String, Codable {
    case expense, income, transfer
}

enum TransactionSource: String, Codable {
    case manual, notification, emailSync, bankSync
}

enum AccountType: String, Codable {
    case debit, credit, cash, investment
}
```

### Backend Models (extend existing SQLModel)

The existing `Transaction`, `Budget`, `User` models will be extended with:

```python
# New fields on existing Transaction model
bank_id: Optional[int] = Field(default=None, foreign_key="bank.id")
currency_code: str = Field(default="PEN")  # Expand from PEN/USD to all LATAM
amount_usd: Optional[float] = None
source: str = Field(default="manual")  # manual, notification, email_sync, bank_sync
raw_notification_text: Optional[str] = None
parse_confidence: Optional[float] = None
account_id: Optional[int] = Field(default=None, foreign_key="account.id")

# New tables
class Bank(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    name: str
    country: str  # ISO 3166-1 alpha-2
    notification_patterns: dict  # JSONB — regex patterns

class Account(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id")
    name: str
    bank_id: Optional[int] = Field(default=None, foreign_key="bank.id")
    account_type: str  # debit, credit, cash, investment
    currency_code: str
    initial_balance: float = 0.0

class LATAMCurrency(SQLModel, table=True):
    code: str = Field(primary_key=True)  # MXN, ARS, etc.
    country: str
    symbol: str
    decimal_places: int = 2
    thousands_separator: str = ","
    decimal_separator: str = "."
```

---

## 6. API Contract (Mobile <-> Backend)

All endpoints are versioned under `/api/v1/`. Authentication via `Authorization: Bearer <jwt>`.

### Authentication
```
POST   /api/v1/auth/apple          # Sign in with Apple
POST   /api/v1/auth/google         # Existing Google OAuth
POST   /api/v1/auth/refresh        # Refresh JWT
GET    /api/v1/auth/me             # Current user profile
DELETE /api/v1/auth/account        # Delete account + data (GDPR)
```

### Transactions
```
GET    /api/v1/transactions        # List with filters (?month, year, category, bank, search, limit, offset)
POST   /api/v1/transactions        # Create
GET    /api/v1/transactions/:id    # Get single
PUT    /api/v1/transactions/:id    # Update
DELETE /api/v1/transactions/:id    # Delete
POST   /api/v1/transactions/parse  # Parse notification text → transaction
POST   /api/v1/transactions/bulk   # Bulk create (for sync)
GET    /api/v1/transactions/export # Export CSV/PDF
```

### Budgets
```
GET    /api/v1/budgets             # List all
POST   /api/v1/budgets             # Create
PUT    /api/v1/budgets/:id         # Update
DELETE /api/v1/budgets/:id         # Delete
GET    /api/v1/budgets/status      # Budget vs actual spending
```

### Dashboard
```
GET    /api/v1/dashboard/summary        # Monthly summary (income, expenses, net)
GET    /api/v1/dashboard/by-category    # Spending breakdown by category
GET    /api/v1/dashboard/monthly-trend  # 12-month trend
GET    /api/v1/dashboard/exchange-rate  # Current exchange rates
```

### Insights (AI-powered)
```
POST   /api/v1/insights/chat       # Conversational finance chat (Claude)
GET    /api/v1/insights/anomalies  # Unusual spending detection
GET    /api/v1/insights/forecast   # End-of-month projection
GET    /api/v1/insights/recurring  # Detected recurring transactions
```

### Accounts
```
GET    /api/v1/accounts            # List user accounts
POST   /api/v1/accounts            # Create account
PUT    /api/v1/accounts/:id        # Update
DELETE /api/v1/accounts/:id        # Delete
```

### Subscriptions
```
POST   /api/v1/subscriptions/verify    # Verify App Store receipt
GET    /api/v1/subscriptions/status    # Current subscription status
```

### Sync
```
POST   /api/v1/sync/email          # Trigger email sync
POST   /api/v1/sync/belvo          # Trigger Belvo bank sync
GET    /api/v1/sync/status         # Last sync info
```

---

## 7. Security Architecture

### iOS Security

| Layer | Implementation |
|-------|---------------|
| Token storage | Keychain Services (never UserDefaults or files) |
| App lock | Face ID / Touch ID via LocalAuthentication |
| Auto-lock | Lock app after 5 min in background |
| Privacy mode | Tap to hide balances (visual blur) |
| Network | Certificate pinning for API calls |
| Data at rest | SwiftData encryption via Data Protection (NSFileProtectionComplete) |
| Sensitive data | Raw notification text deleted locally after 24h |

### Backend Security

| Layer | Implementation |
|-------|---------------|
| Auth | JWT (15 min access, 7 day refresh) |
| Row-level security | Supabase RLS (user_id scoped) |
| Rate limiting | FastAPI middleware (100 req/min general, 10 req/min for AI endpoints) |
| Input validation | Pydantic models with strict typing |
| GDPR/Privacy | DELETE /auth/account purges all user data |
| Notification text | Auto-delete raw text after 24h (cron job) |

---

## 8. Offline-First Strategy

The app works offline with full read capability and queued writes:

1. **SwiftData** is the source of truth for the UI
2. All reads come from local SwiftData first
3. Writes save to SwiftData immediately, then sync to backend
4. A `SyncEngine` manages the queue:
   - Unsynced items marked with `isSynced = false`
   - Background task syncs when connectivity returns
   - Conflict resolution: last-write-wins (server timestamp)
5. Backend sync (email/Belvo) results are pulled on app foreground

---

## 9. Monetization (StoreKit 2)

### Tiers

**Free:**
- 50 transactions/month
- 3 budget categories
- Manual entry only
- Basic dashboard

**Premium ($3.99/month or $29.99/year):**
- Unlimited transactions
- Unlimited budgets
- AI insights + chat
- Notification auto-capture setup
- Email sync
- Belvo bank connection
- Export (CSV/PDF)
- Custom categories
- Widgets

### Implementation
- StoreKit 2 `Product` and `Transaction` APIs
- Server-side receipt verification via App Store Server API
- Entitlements stored in `UserDefaults.appGroup` (shared with extensions)
- Grace period: 7 days after subscription lapses

---

## 10. Localization Strategy

### Currency Formatting by Country

| Country | Currency | Format | Example |
|---------|----------|--------|---------|
| Mexico | MXN | $#,##0.00 | $1,250.00 |
| Argentina | ARS | $#.##0,00 | $125.000,00 |
| Colombia | COP | $#.##0 | $125.000 |
| Chile | CLP | $#.##0 | $1.250 |
| Peru | PEN | S/ #,##0.00 | S/ 125.00 |
| Brazil | BRL | R$ #.##0,00 | R$ 125.000,00 |

### Implementation
- Use iOS `Locale` and `NumberFormatter` with explicit locale identifiers
- String Catalogs (`.xcstrings`) for iOS 17+ localization
- Default language: `es-MX` (largest Spanish-speaking LATAM market)
- All user-facing strings externalized from day one

---

## 11. CI/CD

### GitHub Actions

```yaml
# Triggers: PR to main, push to main
# Jobs:
#   1. swift-build: xcodebuild -scheme Finanzas -sdk iphonesimulator
#   2. swift-test: xcodebuild test (unit + integration tests)
#   3. swiftlint: Lint check
#   4. testflight: (main branch only) Archive + upload to TestFlight via xcodebuild + altool
```

### Backend
- Dockerfile for FastAPI backend
- Deploy to Railway.app or Render.com (low-latency for LATAM)
- GitHub Actions: pytest on PR, auto-deploy on merge to main
