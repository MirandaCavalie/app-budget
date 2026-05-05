import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var currentPage = 0

    var body: some View {
        TabView(selection: $currentPage) {
            WelcomePage()
                .tag(0)

            CountryPickerView()
                .tag(1)

            ShortcutsSetupView()
                .tag(2)

            OnboardingCompletePage()
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

struct WelcomePage: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.tint)

            Text("Finanzas")
                .font(.largeTitle.bold())

            VStack(spacing: 16) {
                FeatureRow(
                    icon: "bell.badge.fill",
                    title: String(localized: "Captura automatica"),
                    description: String(localized: "Registra gastos desde las notificaciones de tu banco")
                )
                FeatureRow(
                    icon: "chart.pie.fill",
                    title: String(localized: "Presupuestos"),
                    description: String(localized: "Controla cuanto gastas en cada categoria")
                )
                FeatureRow(
                    icon: "brain.head.profile",
                    title: String(localized: "Analisis con IA"),
                    description: String(localized: "Entiende tus patrones de gasto con inteligencia artificial")
                )
            }
            .padding(.horizontal, 32)

            Spacer()

            Text(String(localized: "Desliza para continuar"))
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer().frame(height: 40)
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}

struct CountryPickerView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Text(String(localized: "Selecciona tu pais"))
                .font(.title2.bold())

            Text(String(localized: "Esto nos ayuda a configurar tu moneda y bancos"))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140))], spacing: 12) {
                ForEach(SupportedCountry.allCases.filter { $0 != .other }) { country in
                    Button {
                        appState.selectedCountry = country
                        appState.primaryCurrency = country.defaultCurrency
                    } label: {
                        VStack(spacing: 8) {
                            Text(country.flagEmoji)
                                .font(.system(size: 40))
                            Text(country.displayName)
                                .font(.subheadline.weight(.medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(appState.selectedCountry == country ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(appState.selectedCountry == country ? Color.accentColor : .clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)

            Spacer()
        }
    }
}

struct ShortcutsSetupView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.tint)
                    .padding(.top, 40)

                Text(String(localized: "Captura automatica de gastos"))
                    .font(.title2.bold())

                Text(String(localized: "Configura una automatizacion para que Finanzas registre tus gastos cuando tu banco te envie una notificacion"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 16) {
                    SetupStep(number: 1, text: String(localized: "Abre la app Atajos (Shortcuts)"))
                    SetupStep(number: 2, text: String(localized: "Toca Automatizacion → +"))
                    SetupStep(number: 3, text: String(localized: "Selecciona Notificacion de app"))
                    SetupStep(number: 4, text: String(localized: "Elige tu app bancaria (ej: BBVA)"))
                    SetupStep(number: 5, text: String(localized: "Agrega la accion: Finanzas → Guardar transaccion"))
                    SetupStep(number: 6, text: String(localized: "Activa Ejecutar inmediatamente"))
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)

                Button {
                    // Open Shortcuts app
                    if let url = URL(string: "shortcuts://") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label(String(localized: "Abrir Atajos"), systemImage: "arrow.up.forward.app.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.tint)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)

                Text(String(localized: "Puedes configurar esto mas tarde en Ajustes"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct SetupStep: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .font(.caption.bold())
                .frame(width: 24, height: 24)
                .background(.tint)
                .foregroundStyle(.white)
                .clipShape(Circle())
            Text(text)
                .font(.subheadline)
        }
    }
}

struct OnboardingCompletePage: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            Text(String(localized: "Todo listo!"))
                .font(.title.bold())

            Text(String(localized: "Tu app de finanzas esta configurada"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                appState.hasCompletedOnboarding = true
                appState.isLocked = false
            } label: {
                Text(String(localized: "Comenzar"))
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.tint)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 40)

            Spacer().frame(height: 60)
        }
    }
}
