import AuthenticationServices
import Foundation

@Observable
final class AuthManager {
    static let shared = AuthManager()

    var isAuthenticated = false
    private(set) var currentUser: UserProfile?

    private init() {}

    // MARK: - Sign in with Apple

    func handleAppleSignIn(result: Result<ASAuthorization, Error>) async throws {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let identityTokenData = credential.identityToken,
                  let identityToken = String(data: identityTokenData, encoding: .utf8) else {
                throw AuthError.invalidCredential
            }

            let fullName = [
                credential.fullName?.givenName,
                credential.fullName?.familyName,
            ].compactMap { $0 }.joined(separator: " ")

            let response: AuthResponse = try await APIClient.shared.request(
                .signInWithApple(identityToken: identityToken, name: fullName.isEmpty ? nil : fullName),
                body: AppleSignInRequest(identityToken: identityToken, name: fullName.isEmpty ? nil : fullName)
            )

            KeychainHelper.shared.saveAccessToken(response.accessToken)
            KeychainHelper.shared.saveRefreshToken(response.refreshToken)

            currentUser = response.user
            isAuthenticated = true

        case .failure(let error):
            throw AuthError.appleSignInFailed(error)
        }
    }

    // MARK: - Session Management

    func restoreSession() async {
        guard KeychainHelper.shared.getAccessToken() != nil else {
            isAuthenticated = false
            return
        }

        do {
            let user: UserProfile = try await APIClient.shared.request(.me)
            currentUser = user
            isAuthenticated = true
        } catch {
            // Token expired, try refresh
            do {
                try await refreshToken()
            } catch {
                logout()
            }
        }
    }

    func refreshToken() async throws {
        guard let refreshToken = KeychainHelper.shared.getRefreshToken() else {
            throw AuthError.noRefreshToken
        }

        let response: AuthResponse = try await APIClient.shared.request(
            .refreshToken,
            body: RefreshTokenRequest(refreshToken: refreshToken)
        )

        KeychainHelper.shared.saveAccessToken(response.accessToken)
        KeychainHelper.shared.saveRefreshToken(response.refreshToken)
        currentUser = response.user
    }

    func logout() {
        KeychainHelper.shared.deleteAll()
        currentUser = nil
        isAuthenticated = false
    }

    func deleteAccount() async throws {
        let _: EmptyResponse = try await APIClient.shared.request(.deleteAccount)
        logout()
    }
}

// MARK: - Types

enum AuthError: LocalizedError {
    case invalidCredential
    case appleSignInFailed(Error)
    case noRefreshToken
    case sessionExpired

    var errorDescription: String? {
        switch self {
        case .invalidCredential:
            return String(localized: "Credenciales invalidas")
        case .appleSignInFailed(let error):
            return String(localized: "Error al iniciar sesion con Apple: \(error.localizedDescription)")
        case .noRefreshToken:
            return String(localized: "Sesion expirada")
        case .sessionExpired:
            return String(localized: "Tu sesion ha expirado. Inicia sesion nuevamente")
        }
    }
}

struct AppleSignInRequest: Encodable {
    let identityToken: String
    let name: String?
}

struct RefreshTokenRequest: Encodable {
    let refreshToken: String
}

struct AuthResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let user: UserProfile
}

struct EmptyResponse: Decodable {}
