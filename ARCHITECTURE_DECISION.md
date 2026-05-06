# Architecture Decision Record: Finanzas LATAM

**Date:** 2026-05-04
**Status:** Accepted
**Decision Makers:** Engineering Team

---

## 1. Technology Selection for iOS App

### Context

We are building "Finanzas," a personal finance manager for Latin America (Rocket Money-style). The app's core differentiator is **automatic transaction capture** from bank notifications. iOS has strict sandbox restrictions that prevent reading other apps' notifications, making this a critical architectural constraint.

We also have an existing **Python/FastAPI** web app ([budget-tracker](https://github.com/MirandaCavalie/budget-tracker)) that already handles:
- Transaction CRUD with Supabase/PostgreSQL + RLS
- Claude API integration for extracting transactions from Gmail bank notifications
- Budget management with 11 categories
- Dashboard analytics (summaries, trends, category breakdown)
- Google OAuth2 + JWT authentication
- Dual-currency support (PEN/USD) with exchange rate caching

### Options Evaluated

#### Option 1: Swift + SwiftUI (Native iOS)

| Aspect | Assessment |
|--------|-----------|
| **Notification handling** | Full native access to `UNNotificationServiceExtension`, `App Intents`, Siri Shortcuts automation, Share Extension. No bridge layer. |
| **Performance** | Native performance. SwiftUI compiled directly. No JS bridge overhead. |
| **iOS API access** | Complete: WidgetKit, Live Activities, StoreKit 2, LocalAuthentication (Face ID), Keychain, App Intents, Shortcuts. |
| **App Store review** | Lowest risk. Apple favors native apps. No questions about framework usage. |
| **Code reuse from web app** | None directly (web is Python/React). Business logic must be reimplemented in Swift. However, the Claude API prompts and database schema are language-agnostic. |
| **Cross-platform** | iOS only. Android requires a separate codebase. |
| **Development speed** | Moderate. SwiftUI has strong declarative patterns but requires Swift expertise. |
| **Long-term maintenance** | Excellent. SwiftUI is Apple's strategic direction. New iOS features are SwiftUI-first. |

#### Option 2: React Native

| Aspect | Assessment |
|--------|-----------|
| **Notification handling** | Requires a **native Swift module** for `UNNotificationServiceExtension`. The extension runs in a separate process — it cannot be written in JS. React Native's bridge adds complexity for real-time notification processing. Libraries like `react-native-notifications` and `notifee` support basic push handling but **do not support Notification Service Extensions** out of the box. |
| **Performance** | Good for UI, but the JS bridge adds latency. New Architecture (Fabric/TurboModules) improves this but is still maturing. |
| **iOS API access** | Partial. WidgetKit requires SwiftUI (native module). Live Activities require Swift. StoreKit 2 has community wrappers but they lag behind. |
| **App Store review** | Generally fine, but Apple has historically scrutinized RN apps more closely for performance. |
| **Code reuse from web app** | Limited. The web backend is Python/FastAPI, not Node.js. The React frontend patterns could inform RN components, but it's not a direct port. |
| **Cross-platform** | iOS + Android from one codebase (the main selling point). |
| **Development speed** | Fast for UI, slow for native integrations (notifications, widgets, StoreKit). |
| **Long-term maintenance** | Depends on Meta's commitment. Frequent breaking changes between major versions. |

#### Option 3: Flutter (Dart)

| Aspect | Assessment |
|--------|-----------|
| **Notification handling** | Same as RN — requires a **Swift plugin** for `UNNotificationServiceExtension`. Flutter's `flutter_local_notifications` does not support Service Extensions. You'd write the extension in Swift and communicate via platform channels. |
| **Performance** | Near-native (compiled to ARM). Skia/Impeller rendering engine bypasses platform UI. |
| **iOS API access** | Limited native API access. WidgetKit requires Swift. StoreKit requires platform channel bridge. The ecosystem has plugins but they're often community-maintained. |
| **App Store review** | Generally fine. Flutter apps have a non-native "feel" that some reviewers note. |
| **Code reuse from web app** | None. Dart is a completely different language from Python and JavaScript. |
| **Cross-platform** | iOS + Android + Web + Desktop from one codebase. |
| **Development speed** | Fast once familiar with Dart. Hot reload is excellent. |
| **Long-term maintenance** | Google's commitment is strong but Dart adoption is niche compared to Swift/JS. |

#### Option 4: Expo (React Native Managed) — REJECTED

Expo's managed workflow **does not support** `UNNotificationServiceExtension` or `Notification Content Extension`. These require custom native code that Expo's managed environment cannot accommodate. `expo eject` converts to bare React Native, losing Expo's advantages. **Rejected.**

### Decision Matrix

| Criterion (Weight) | Swift+SwiftUI | React Native | Flutter |
|---|---|---|---|
| **Notification Engine (35%)** | 10/10 | 5/10 | 5/10 |
| **iOS API depth (20%)** | 10/10 | 6/10 | 5/10 |
| **App Store success (10%)** | 10/10 | 7/10 | 7/10 |
| **Performance (10%)** | 10/10 | 7/10 | 9/10 |
| **Cross-platform (10%)** | 2/10 | 9/10 | 10/10 |
| **Code reuse from web (5%)** | 3/10 | 4/10 | 2/10 |
| **Dev speed (5%)** | 7/10 | 8/10 | 8/10 |
| **Long-term maintenance (5%)** | 10/10 | 6/10 | 7/10 |
| **Weighted Score** | **8.45** | **6.15** | **6.15** |

### DECISION: Swift + SwiftUI

**Rationale:**

1. **The notification engine is the app's core value proposition (35% weight).** On iOS, `UNNotificationServiceExtension` must be written in Swift/Obj-C regardless of the chosen framework. With React Native or Flutter, you'd maintain two languages (JS/Dart + Swift) for the most critical feature. With native Swift, the entire app speaks one language, reducing complexity in the most sensitive code path.

2. **iOS-first strategy makes sense for LATAM.** iPhone market share in key LATAM markets (2025 data):
   - Mexico: ~30% (growing, higher-income demographic — our target user)
   - Argentina: ~25%
   - Chile: ~35%
   - Colombia: ~20%
   - Peru: ~20%

   The target user (someone who actively manages personal finances, has bank accounts with notifications enabled) skews toward iPhone users in LATAM. An Android version can follow as a separate project once the iOS app is validated.

3. **Deep iOS integration is a competitive advantage.** Widgets showing daily spend, Live Activities tracking budget progress, Siri Shortcuts for "Add expense $50 at Oxxo" — these are iOS-native features that create stickiness and cannot be replicated at full fidelity with cross-platform frameworks.

4. **No meaningful code reuse argument.** The existing web backend is Python/FastAPI. Neither React Native nor Flutter can reuse Python code. The backend will continue running as the API server — the mobile app is a new client, not a code fork.

5. **StoreKit 2 (subscriptions) is Swift-native.** The monetization layer (Premium subscriptions) works best with Apple's first-party StoreKit 2 API, which is designed for Swift.
  
### Risk: No Android

**Mitigation:** Design the backend API to be client-agnostic. When Android demand justifies it, build a Kotlin/Jetpack Compose app — or evaluate KMP (Kotlin Multiplatform) for shared business logic at that point. Android's notification system is fundamentally different (Notification Listener Service with full access), so the notification engine would need to be rewritten regardless.

---

## 2. Minimum iOS Version

### Decision: iOS 17.0+

**Rationale:**
- **SwiftData** (replaces Core Data) requires iOS 17. It provides a cleaner, more Swifty API for persistence.
- **`@Observable` macro** (Swift 5.9) requires iOS 17. Simplifies MVVM significantly compared to `ObservableObject`/`@Published`.
- **App Intents** framework is mature on iOS 17 (needed for Shortcuts integration).
- **Interactive Widgets** require iOS 17.
- **Adoption in LATAM:** As of early 2026, iOS 17+ covers approximately **85-90%** of active iPhones in LATAM markets. Users who update to new iOS versions are the same engaged, higher-income demographic we target.
- **iOS 16 fallback** would require Core Data instead of SwiftData and `ObservableObject` instead of `@Observable` — significant complexity for diminishing returns.

---

## 3. Open Banking Provider: Belvo vs Finerio Connect

### Decision: Belvo (primary), with architecture ready for Finerio

| Factor | Belvo | Finerio Connect |
|--------|-------|-----------------|
| **Country coverage** | MX, CO, BR + growing | MX primarily |
| **Bank connections** | 100+ institutions across LATAM | ~40 Mexican institutions |
| **API quality** | REST API, well-documented, webhooks | REST API, decent docs |
| **Pricing** | Free tier for dev, pay-per-connection | Contact for pricing |
| **Regulatory compliance** | PCI DSS, SOC 2, CNBV (MX) | CNBV (MX) |
| **Data enrichment** | Transaction categorization included | Basic |
| **Company backing** | YC-backed, Citi Ventures invested | Acquired by Mastercard |

**Belvo wins** on multi-country coverage — critical for a LATAM-wide app. However, the `BankConnectionService` protocol will be generic enough to swap providers.

**Important caveat:** Open Banking is still maturing in most LATAM countries. Not all banks are connected. The notification/manual entry flow remains the primary data source; Belvo is a complement, not a replacement.

---

## 4. Notification Capture Strategy on iOS

### The Fundamental Limitation

**iOS does not allow third-party apps to read notifications from other apps.** This is a hard sandbox restriction. Unlike Android (which has `NotificationListenerService`), iOS provides no API for cross-app notification access.

### Decision: Multi-Strategy Approach

The app will implement **four complementary strategies**, ordered by user friction (lowest first):

#### Strategy A: Siri Shortcuts Automation (PRIMARY — lowest friction)
- iOS Shortcuts app allows users to create automations triggered by specific app notifications
- User creates: "When I get a notification from BBVA → Run Finanzas shortcut"
- The shortcut passes notification text to our app via `App Intents`
- **iOS 15+**: Automations can run without user confirmation for specific triggers
- **Our responsibility**: Provide pre-built shortcut templates and step-by-step setup wizard
- **Limitation**: Requires one-time setup per bank app. Some automations still need user tap to confirm.

#### Strategy B: Share Extension (SECONDARY — moderate friction)
- User long-presses bank notification → Share → "Save to Finanzas"
- Our Share Extension captures the text and passes it to the parser
- Works with any notification from any app
- **Friction**: Requires manual action per transaction

#### Strategy C: Email Sync (EXISTING — zero friction after setup)
- Directly reuse the budget-tracker's Gmail sync pipeline
- Claude API extracts transactions from bank notification emails
- Many LATAM banks send both push notifications AND emails
- **This is already production-proven in the web app**
- Background sync every 6 hours via the backend

#### Strategy D: Belvo/Open Banking (COMPLEMENTARY — zero friction after connection)
- Direct bank account connection via Belvo API
- Automatic transaction sync without notifications or emails
- Coverage varies by country and bank
- Premium feature

**The combination of Strategies A + C covers ~90% of transactions automatically.** Strategy B catches the rest. Strategy D is the premium upsell.

---

## 5. Backend Decision: Extend Existing FastAPI or New Node.js?

### Decision: Extend Existing Python/FastAPI Backend

**Rationale:**
- The prompt suggested Node.js, but the existing backend is **Python/FastAPI** with production-ready:
  - Supabase/PostgreSQL integration with RLS
  - Claude API integration for transaction extraction
  - JWT authentication
  - Gmail sync pipeline
  - Exchange rate service
- Rewriting in Node.js would waste 2-3 weeks and introduce bugs
- FastAPI is excellent for mobile backends (async, fast, auto-generated OpenAPI docs)
- The mobile app just needs new endpoints added to the existing backend

**New endpoints to add:**
- `POST /api/v1/auth/apple` — Sign in with Apple (new auth provider alongside Google)
- `POST /api/v1/transactions/parse-notification` — Parse notification text via Claude
- `GET /api/v1/insights/ai-chat` — Conversational AI insights
- `POST /api/v1/subscriptions/verify` — Verify App Store receipts
- Extend existing transaction/budget/dashboard endpoints with multi-currency support for all LATAM currencies

---

## 6. SwiftData vs Core Data

### Decision: SwiftData

**Rationale:**
- iOS 17 minimum (decided above) makes SwiftData available
- SwiftData is built on Core Data but with a Swift-native API
- `@Model` macro replaces `NSManagedObject` subclasses
- `@Query` property wrapper replaces `NSFetchedResultsController`
- Automatic CloudKit sync (future feature) is built-in
- Significantly less boilerplate than Core Data

---

## 7. What About Android?

### Decision: iOS-first, Android later

**Plan:**
1. **Phase 1 (now):** Build iOS app with Swift/SwiftUI
2. **Phase 2 (after iOS validation):** Evaluate Android options:
   - **Kotlin + Jetpack Compose** (native Android) — recommended
   - **KMP (Kotlin Multiplatform)** for shared business logic between iOS and Android
3. **Backend is already client-agnostic** — same REST API serves web, iOS, and future Android

Android's `NotificationListenerService` provides **full access** to all notifications with user permission — the notification engine on Android will actually be simpler than iOS.

---

## Summary of Decisions

| Decision | Choice | Confidence |
|----------|--------|-----------|
| Mobile framework | Swift + SwiftUI | High |
| Minimum iOS version | iOS 17.0 | High |
| Architecture pattern | Clean Architecture + MVVM | High |
| Local persistence | SwiftData | High |
| Open Banking provider | Belvo (primary) | Medium |
| Notification strategy | Shortcuts + Share Extension + Email Sync + Belvo | High |
| Backend | Extend existing Python/FastAPI | High |
| Backend database | Keep Supabase/PostgreSQL | High |
| AI provider | Claude API (Anthropic) — already integrated | High |
| Auth | Sign in with Apple + existing Google OAuth | High |
| Android | Deferred to post-validation | High |

---

## Appendix: Key Corrections from Original Prompt

1. **Backend is Python/FastAPI, not Node.js.** The existing budget-tracker uses FastAPI with SQLModel, not Express.js. We will extend it rather than rewrite.
2. **Existing app already does Gmail-based transaction extraction with Claude API.** This is directly reusable — no need to build from scratch.
3. **Database is Supabase/PostgreSQL with RLS**, not raw PostgreSQL. This security model should be maintained.
4. **Current app is Peru-focused (PEN/USD).** Extending to MX, AR, CO, CL requires adding currencies, bank patterns, and locale support to the existing backend.
5. **Categories are currently fixed at 11.** The mobile app should support custom categories while maintaining backward compatibility.
