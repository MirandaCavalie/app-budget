import Foundation

enum HTTPMethod: String {
    case GET, POST, PUT, DELETE
}

struct APIEndpoint {
    let path: String
    let method: HTTPMethod
    var queryItems: [(String, String)] = []

    // MARK: - Auth

    static func signInWithApple(identityToken: String, name: String?) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/auth/apple", method: .POST)
    }

    static let refreshToken = APIEndpoint(path: "/api/v1/auth/refresh", method: .POST)
    static let me = APIEndpoint(path: "/api/v1/auth/me", method: .GET)
    static let deleteAccount = APIEndpoint(path: "/api/v1/auth/account", method: .DELETE)

    // MARK: - Transactions

    static func transactions(month: Int? = nil, year: Int? = nil, category: String? = nil) -> APIEndpoint {
        var items: [(String, String)] = []
        if let month { items.append(("month", "\(month)")) }
        if let year { items.append(("year", "\(year)")) }
        if let category { items.append(("category", category)) }
        return APIEndpoint(path: "/api/v1/transactions", method: .GET, queryItems: items)
    }

    static let createTransaction = APIEndpoint(path: "/api/v1/transactions", method: .POST)

    static func updateTransaction(id: Int) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/transactions/\(id)", method: .PUT)
    }

    static func deleteTransaction(id: Int) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/transactions/\(id)", method: .DELETE)
    }

    static let parseNotification = APIEndpoint(path: "/api/v1/transactions/parse", method: .POST)

    // MARK: - Budgets

    static let budgets = APIEndpoint(path: "/api/v1/budgets", method: .GET)
    static let createBudget = APIEndpoint(path: "/api/v1/budgets", method: .POST)

    static func updateBudget(id: Int) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/budgets/\(id)", method: .PUT)
    }

    static func deleteBudget(id: Int) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/budgets/\(id)", method: .DELETE)
    }

    static func budgetStatus(month: Int, year: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/budgets/status",
            method: .GET,
            queryItems: [("month", "\(month)"), ("year", "\(year)")]
        )
    }

    // MARK: - Dashboard

    static func dashboardSummary(month: Int, year: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/dashboard/summary",
            method: .GET,
            queryItems: [("month", "\(month)"), ("year", "\(year)")]
        )
    }

    static func byCategory(month: Int, year: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/dashboard/by-category",
            method: .GET,
            queryItems: [("month", "\(month)"), ("year", "\(year)")]
        )
    }

    static func monthlyTrend(year: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/dashboard/monthly-trend",
            method: .GET,
            queryItems: [("year", "\(year)")]
        )
    }

    static let exchangeRate = APIEndpoint(path: "/api/v1/dashboard/exchange-rate", method: .GET)

    // MARK: - Insights

    static let aiChat = APIEndpoint(path: "/api/v1/insights/chat", method: .POST)
    static let anomalies = APIEndpoint(path: "/api/v1/insights/anomalies", method: .GET)
    static let forecast = APIEndpoint(path: "/api/v1/insights/forecast", method: .GET)

    // MARK: - Sync

    static let syncEmail = APIEndpoint(path: "/api/v1/sync/email", method: .POST)
    static let syncStatus = APIEndpoint(path: "/api/v1/sync/status", method: .GET)
}
