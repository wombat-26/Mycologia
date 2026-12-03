import Foundation

/// Content language follows the app's resolved localisation (system or per-app language in Settings).
enum Lang {
    static let isGerman: Bool = {
        let preferred = Bundle.main.preferredLocalizations.first ?? "en"
        return preferred.hasPrefix("de")
    }()

    static func pick(_ en: String, _ de: String) -> String { isGerman ? de : en }
}
