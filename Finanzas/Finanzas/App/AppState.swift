import SwiftUI

@Observable
final class AppState {
    var isAuthenticated = false
    var hasCompletedOnboarding = false
    var currentUser: UserProfile?
    var selectedCountry: SupportedCountry?
    var primaryCurrency: SupportedCurrency = .MXN
    var isLocked = true
    var isPremium = false

    func reset() {
        isAuthenticated = false
        hasCompletedOnboarding = false
        currentUser = nil
        selectedCountry = nil
        isLocked = true
        isPremium = false
    }
}

struct UserProfile: Codable {
    let id: Int
    let email: String
    let name: String
    let country: SupportedCountry
    let primaryCurrency: SupportedCurrency
}

enum SupportedCountry: String, Codable, CaseIterable, Identifiable {
    case mexico = "MX"
    case argentina = "AR"
    case colombia = "CO"
    case chile = "CL"
    case peru = "PE"
    case brazil = "BR"
    case other = "OTHER"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .mexico: return String(localized: "Mexico")
        case .argentina: return String(localized: "Argentina")
        case .colombia: return String(localized: "Colombia")
        case .chile: return String(localized: "Chile")
        case .peru: return String(localized: "Peru")
        case .brazil: return String(localized: "Brasil")
        case .other: return String(localized: "Otro")
        }
    }

    var defaultCurrency: SupportedCurrency {
        switch self {
        case .mexico: return .MXN
        case .argentina: return .ARS
        case .colombia: return .COP
        case .chile: return .CLP
        case .peru: return .PEN
        case .brazil: return .BRL
        case .other: return .USD
        }
    }

    var flagEmoji: String {
        switch self {
        case .mexico: return "\u{1F1F2}\u{1F1FD}"
        case .argentina: return "\u{1F1E6}\u{1F1F7}"
        case .colombia: return "\u{1F1E8}\u{1F1F4}"
        case .chile: return "\u{1F1E8}\u{1F1F1}"
        case .peru: return "\u{1F1F5}\u{1F1EA}"
        case .brazil: return "\u{1F1E7}\u{1F1F7}"
        case .other: return "\u{1F30E}"
        }
    }
}
