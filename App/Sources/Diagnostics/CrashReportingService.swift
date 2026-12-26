import Foundation
import PostHog

public enum CrashReportingConfig {
    public static let defaultHost = "https://eu.i.posthog.com"

    public static func sanitizedAPIKey(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty,
              trimmed != "$(POSTHOG_API_KEY)",
              !trimmed.hasPrefix("phc_YOUR_"),
              trimmed.hasPrefix("phc_") else {
            return nil
        }
        return trimmed
    }

    public static func sanitizedHost(_ raw: String?) -> String {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty,
              trimmed != "$(POSTHOG_HOST)",
              let url = URL(string: trimmed),
              url.scheme?.lowercased() == "https",
              url.host != nil else {
            return defaultHost
        }
        return trimmed
    }

    public static var apiKey: String? {
        sanitizedAPIKey(Bundle.main.object(forInfoDictionaryKey: "POSTHOG_API_KEY") as? String)
    }

    public static var host: String {
        sanitizedHost(Bundle.main.object(forInfoDictionaryKey: "POSTHOG_HOST") as? String)
    }
}

@MainActor
public enum CrashReportingService {
    private static var configured = false

    /// Configures anonymous-only PostHog crash/exception capture. No profiles, replay, or analytics.
    public static func configureIfAvailable() {
        guard !configured, let key = CrashReportingConfig.apiKey else { return }
        let config = PostHogConfig(projectToken: key, host: CrashReportingConfig.host)
        config.personProfiles = .never
        config.disableGeoIp = true
        config.enableSwizzling = false
        config.surveys = false
        config.rageClickConfig.enabled = false
        config.captureAutocaptureElementText = false
        config.capturePushNotificationSubscriptions = false
        config.capturePushNotificationOpened = false
        config.setDefaultPersonProperties = false
        config.captureApplicationLifecycleEvents = false
        config.captureScreenViews = false
        config.captureElementInteractions = false
        config.sessionReplay = false
        config.preloadFeatureFlags = false
        config.sendFeatureFlagEvent = false
        config.errorTrackingConfig.autoCapture = true
        config.errorTrackingConfig.exceptionSteps.enabled = false
        config.debug = false
        PostHogSDK.shared.setup(config)
        configured = true
    }

    public static func captureError(_ error: Error, context: [String: String] = [:]) {
        guard configured else { return }
        PostHogSDK.shared.captureException(error, properties: context)
    }
}
