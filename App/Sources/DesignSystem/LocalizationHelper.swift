import Foundation

/// Resolves a string key against the active app locale bundle, falling back cleanly to the key itself.
func L(_ key: String) -> String {
    Bundle.main.localizedString(forKey: key, value: key, table: nil)
}
