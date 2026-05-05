import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        Group {
            if !appState.isAuthenticated {
                LoginView()
            } else if !appState.hasCompletedOnboarding {
                OnboardingView()
            } else if appState.isLocked {
                LockScreenView()
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut, value: appState.isAuthenticated)
        .animation(.easeInOut, value: appState.hasCompletedOnboarding)
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label(String(localized: "Inicio"), systemImage: "house.fill")
                }

            TransactionListView()
                .tabItem {
                    Label(String(localized: "Movimientos"), systemImage: "list.bullet")
                }

            BudgetListView()
                .tabItem {
                    Label(String(localized: "Presupuesto"), systemImage: "chart.pie.fill")
                }

            InsightsView()
                .tabItem {
                    Label(String(localized: "Analisis"), systemImage: "brain.head.profile")
                }

            SettingsView()
                .tabItem {
                    Label(String(localized: "Ajustes"), systemImage: "gearshape.fill")
                }
        }
    }
}

// MARK: - Placeholder Views (replaced by feature modules)

struct LoginView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.tint)

            Text("Finanzas")
                .font(.largeTitle.bold())

            Text(String(localized: "Tu dinero, bajo control"))
                .font(.title3)
                .foregroundStyle(.secondary)

            Spacer()

            SignInWithAppleButton()
                .frame(height: 50)
                .padding(.horizontal, 40)

            Spacer()
                .frame(height: 40)
        }
    }
}

struct SignInWithAppleButton: View {
    var body: some View {
        Button(action: {
            // Sign in with Apple flow
        }) {
            HStack {
                Image(systemName: "apple.logo")
                Text(String(localized: "Continuar con Apple"))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.primary)
            .foregroundStyle(.background)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

struct LockScreenView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.fill")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text(String(localized: "Desbloquear Finanzas"))
                .font(.title2)

            Button(String(localized: "Usar Face ID")) {
                // Trigger biometric auth
                appState.isLocked = false
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

#Preview {
    ContentView()
        .environment(AppState())
}
