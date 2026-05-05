import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            List {
                Section(String(localized: "Cuenta")) {
                    if let user = appState.currentUser {
                        LabeledContent(String(localized: "Nombre"), value: user.name)
                        LabeledContent(String(localized: "Email"), value: user.email)
                    }

                    NavigationLink {
                        Text("Subscription Management")
                    } label: {
                        HStack {
                            Label(String(localized: "Suscripcion"), systemImage: "star.fill")
                            Spacer()
                            Text(appState.isPremium ? "Premium" : "Free")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section(String(localized: "Preferencias")) {
                    NavigationLink {
                        CountryPickerView()
                    } label: {
                        HStack {
                            Label(String(localized: "Pais"), systemImage: "globe")
                            Spacer()
                            if let country = appState.selectedCountry {
                                Text("\(country.flagEmoji) \(country.displayName)")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    NavigationLink {
                        CategoryManagementView()
                    } label: {
                        Label(String(localized: "Categorias"), systemImage: "tag.fill")
                    }
                }

                Section(String(localized: "Notificaciones")) {
                    NavigationLink {
                        ShortcutsSetupView()
                    } label: {
                        Label(String(localized: "Configurar captura automatica"), systemImage: "bell.badge.fill")
                    }
                }

                Section(String(localized: "Datos")) {
                    NavigationLink {
                        ExportDataView()
                    } label: {
                        Label(String(localized: "Exportar datos"), systemImage: "square.and.arrow.up")
                    }

                    Button(role: .destructive) {
                        // Delete account flow
                    } label: {
                        Label(String(localized: "Eliminar cuenta y datos"), systemImage: "trash")
                    }
                }

                Section(String(localized: "Acerca de")) {
                    LabeledContent(String(localized: "Version"), value: "1.0.0")

                    Link(destination: URL(string: "https://finanzas.app/privacy")!) {
                        Label(String(localized: "Politica de privacidad"), systemImage: "hand.raised.fill")
                    }

                    Link(destination: URL(string: "https://finanzas.app/terms")!) {
                        Label(String(localized: "Terminos de uso"), systemImage: "doc.text.fill")
                    }
                }

                Section {
                    Button(String(localized: "Cerrar sesion")) {
                        AuthManager.shared.logout()
                        appState.reset()
                    }
                }
            }
            .navigationTitle(String(localized: "Ajustes"))
        }
    }
}

struct ExportDataView: View {
    var body: some View {
        List {
            Button {
                // Export CSV
            } label: {
                Label(String(localized: "Exportar CSV"), systemImage: "tablecells")
            }

            Button {
                // Export PDF
            } label: {
                Label(String(localized: "Exportar PDF"), systemImage: "doc.fill")
            }
        }
        .navigationTitle(String(localized: "Exportar datos"))
    }
}

struct CategoryManagementView: View {
    var body: some View {
        List {
            ForEach(TransactionCategory.allCases) { category in
                Label(category.displayName, systemImage: category.systemImage)
            }
        }
        .navigationTitle(String(localized: "Categorias"))
    }
}
