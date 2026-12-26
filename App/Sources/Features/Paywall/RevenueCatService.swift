import Foundation
import RevenueCat

public enum RevenueCatConfig {
    public static let entitlementID = "grade5_pro"
    public static let lifetimeProductID = "com.chromaticly.app.lifetime"
    public static let sprintProductID = "com.chromaticly.app.sprint_3m"
    public static let privacyPolicyURL = URL(string: "https://chromaticly.com/privacy")!
    public static let supportURL = URL(string: "https://chromaticly.com/support")!
    public static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    public static func sanitizedAPIKey(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty,
              trimmed != "$(REVENUECAT_API_KEY)",
              !trimmed.hasPrefix("appl_YOUR_"),
              trimmed.hasPrefix("appl_") else {
            return nil
        }
        return trimmed
    }

    public static var apiKey: String? {
        sanitizedAPIKey(Bundle.main.object(forInfoDictionaryKey: "REVENUECAT_API_KEY") as? String)
    }

    public static var isConfigured: Bool {
        Purchases.isConfigured
    }

    public static func configureIfAvailable() {
        guard let key = apiKey, !Purchases.isConfigured else { return }
        // Child-safe privacy configuration: anonymous App User ID, no IDFA/ad attribution.
        Purchases.logLevel = .warn
        Purchases.configure(withAPIKey: key)
    }
}

public enum EntitlementPolicy: Sendable {
    public static let freeDailyTodaySessions = 1
    public static let freePreviewGuideCount = 2

    public static func canAccessTodaySession(sessionsCompletedToday: Int, isUnlocked: Bool) -> Bool {
        isUnlocked || sessionsCompletedToday < freeDailyTodaySessions
    }

    public static func canAccessLab(_ lab: TactileLabKind, isUnlocked: Bool) -> Bool {
        lab == .clefs || isUnlocked
    }

    public static func canAccessSectionDrill(isUnlocked: Bool) -> Bool {
        isUnlocked
    }

    public static func canAccessGuide(at index: Int, isUnlocked: Bool) -> Bool {
        isUnlocked || (index >= 0 && index < freePreviewGuideCount)
    }

    public static func canAccessMockPaper(isFullPaper: Bool, completedMiniCount: Int, isUnlocked: Bool) -> Bool {
        isUnlocked || (!isFullPaper && completedMiniCount < 1)
    }

    public static func isActive(entitlementsActive: Bool) -> Bool {
        entitlementsActive
    }
}

public enum PurchaseOutcome: Equatable, Sendable {
    case unlocked
    case cancelled
    case pendingApproval
    case noActiveEntitlement
    case notConfigured
    case failed(String)
}

@MainActor
public enum RevenueCatService {
    /// Returns `true`/`false` for a verified server/cache response, or `nil` on transient failure.
    public static func fetchEntitlementActive() async -> Bool? {
        guard Purchases.isConfigured else { return false }
        guard let info = try? await Purchases.shared.customerInfo() else { return nil }
        return EntitlementPolicy.isActive(
            entitlementsActive: info.entitlements[RevenueCatConfig.entitlementID]?.isActive == true
        )
    }

    public static func observeEntitlementUpdates(
        onChange: @escaping @MainActor (Bool) -> Void
    ) -> Task<Void, Never> {
        guard Purchases.isConfigured else {
            return Task {}
        }
        return Task { @MainActor in
            for await info in Purchases.shared.customerInfoStream {
                let active = EntitlementPolicy.isActive(
                    entitlementsActive: info.entitlements[RevenueCatConfig.entitlementID]?.isActive == true
                )
                onChange(active)
            }
        }
    }

    public static func fetchCurrentOffering() async -> Offering? {
        guard Purchases.isConfigured else { return nil }
        return (try? await Purchases.shared.offerings())?.current
    }

    public static func purchase(_ package: Package) async -> PurchaseOutcome {
        guard Purchases.isConfigured else { return .notConfigured }
        do {
            let result = try await Purchases.shared.purchase(package: package)
            if result.userCancelled {
                return .cancelled
            }
            if result.customerInfo.entitlements[RevenueCatConfig.entitlementID]?.isActive == true {
                return .unlocked
            }
            return .noActiveEntitlement
        } catch let error as ErrorCode where error == .paymentPendingError {
            return .pendingApproval
        } catch let error as NSError where error.domain == ErrorCode.errorDomain && error.code == ErrorCode.paymentPendingError.rawValue {
            return .pendingApproval
        } catch {
            return .failed("Couldn't complete the purchase. Please check your connection and try again.")
        }
    }

    public static func restore() async -> PurchaseOutcome {
        guard Purchases.isConfigured else { return .notConfigured }
        do {
            let info = try await Purchases.shared.restorePurchases()
            if info.entitlements[RevenueCatConfig.entitlementID]?.isActive == true {
                return .unlocked
            }
            return .noActiveEntitlement
        } catch {
            return .failed("Couldn't restore purchases right now. Please check your connection and try again.")
        }
    }
}
