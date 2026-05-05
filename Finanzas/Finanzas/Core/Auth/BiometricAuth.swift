import LocalAuthentication
import Foundation

final class BiometricAuth {
    enum BiometricType {
        case faceID
        case touchID
        case none
    }

    static var availableBiometric: BiometricType {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }

        switch context.biometryType {
        case .faceID:
            return .faceID
        case .touchID:
            return .touchID
        default:
            return .none
        }
    }

    static func authenticate() async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = String(localized: "Cancelar")

        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: String(localized: "Desbloquear Finanzas")
            )
        } catch {
            return false
        }
    }
}
