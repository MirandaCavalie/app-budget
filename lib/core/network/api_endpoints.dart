class ApiEndpoints {
  // Auth
  static const String authApple = '/api/v1/auth/apple';
  static const String authGoogle = '/api/v1/auth/google-mobile';
  static const String authRefresh = '/api/v1/auth/refresh';

  // Transactions
  static const String transactions = '/api/v1/transactions';
  static const String parseNotification = '/api/v1/transactions/parse-notification';

  // Budgets
  static const String budgets = '/api/v1/budgets';

  // Accounts
  static const String accounts = '/api/v1/accounts';

  // Dashboard
  static const String dashboardSummary = '/api/v1/dashboard/summary';

  // Insights
  static const String insightsChat = '/api/v1/insights/chat';
  static const String insightsMonthlySummary = '/api/v1/insights/monthly-summary';
  static const String insightsAnomalies = '/api/v1/insights/anomalies';

  // Sync
  static const String syncGmail = '/api/v1/sync/gmail';

  // Exchange rate
  static const String exchangeRate = '/api/v1/exchange-rate';
}
