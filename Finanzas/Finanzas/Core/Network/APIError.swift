import Foundation

enum APIError: LocalizedError {
    case invalidResponse
    case unauthorized
    case rateLimited
    case serverError(statusCode: Int, message: String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return String(localized: "Respuesta invalida del servidor")
        case .unauthorized:
            return String(localized: "Sesion expirada. Inicia sesion nuevamente")
        case .rateLimited:
            return String(localized: "Demasiadas solicitudes. Intenta en unos minutos")
        case .serverError(let code, let message):
            return String(localized: "Error del servidor (\(code)): \(message)")
        case .decodingError:
            return String(localized: "Error al procesar la respuesta")
        case .networkError:
            return String(localized: "Error de conexion. Verifica tu internet")
        }
    }
}
