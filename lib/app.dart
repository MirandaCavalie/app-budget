import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/onboarding/welcome_screen.dart';
import 'presentation/screens/onboarding/auth_screen.dart';
import 'presentation/screens/onboarding/currency_setup_screen.dart';
import 'presentation/screens/onboarding/shortcuts_setup_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/transactions/add_transaction_screen.dart';
import 'presentation/screens/transactions/transaction_detail_screen.dart';
import 'presentation/screens/budgets/create_budget_screen.dart';
import 'presentation/screens/accounts/add_account_screen.dart';
import 'presentation/screens/settings/profile_screen.dart';
import 'presentation/screens/settings/categories_screen.dart';

final _router = GoRouter(
  initialLocation: '/welcome',
  routes: [
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/auth',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/currency-setup',
      builder: (context, state) => const CurrencySetupScreen(),
    ),
    GoRoute(
      path: '/shortcuts-setup',
      builder: (context, state) => const ShortcutsSetupScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => HomeScreen(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/transactions',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/budgets',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/insights',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SizedBox.shrink(),
        ),
      ],
    ),
    GoRoute(
      path: '/add-transaction',
      builder: (context, state) => const AddTransactionScreen(),
    ),
    GoRoute(
      path: '/transaction/:id',
      builder: (context, state) => TransactionDetailScreen(
        transactionId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/create-budget',
      builder: (context, state) => const CreateBudgetScreen(),
    ),
    GoRoute(
      path: '/add-account',
      builder: (context, state) => const AddAccountScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoriesScreen(),
    ),
  ],
);

class FinanzasApp extends ConsumerWidget {
  const FinanzasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Finanzas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      locale: const Locale('es', 'PE'),
      supportedLocales: const [
        Locale('es', 'PE'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}
