import RevenueCat
import RevenueCatUI
import SwiftUI

public enum RevenueCatConfig {
    /// Set via Info.plist / environment at release time; never hardcode live keys in source.
    public static var apiKey: String? {
        Bundle.main.object(forInfoDictionaryKey: "REVENUECAT_API_KEY") as? String
    }

    public static let entitlementID = "grade5_pro"

    public static func configureIfAvailable() {
        guard let key = apiKey, !key.isEmpty else { return }
        // Child-safe privacy configuration: anonymous App User ID, no IDFA/ad attribution.
        Purchases.logLevel = .warn
        Purchases.configure(withAPIKey: key)
    }
}

public struct Grade5PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    @State private var offerings: Offerings?
    @State private var isLoading = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ChromaticlySpacing.sectionGap) {
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Grade 5 Lifetime Pass")
                                .font(.title2.bold())
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                            Text("Everything needed to pass the 75-mark ABRSM Grade 5 online exam — for less than a single private lesson.")
                                .font(.subheadline)
                                .foregroundStyle(ChromaticlyColor.inkSecondary)

                            Divider()
                            featureRow("Every Grade 5 topic, plus Grade 1–4 refreshers when needed")
                            featureRow("Spaced-repetition pacing timed to your exam date")
                            featureRow("Unlimited 75-mark timed Mock Papers")
                            featureRow("Interactive Clef Explorer, Transposition Lab & Rhythm Pad")
                            featureRow("Family Sharing included · Zero ads or tracking")
                        }
                    }

                    if let current = offerings?.current {
                        ForEach(current.availablePackages) { pkg in
                            Button {
                                purchase(pkg)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(pkg.storeProduct.localizedTitle)
                                            .font(.headline)
                                        Text(pkg.storeProduct.localizedDescription)
                                            .font(.caption)
                                            .opacity(0.85)
                                    }
                                    Spacer()
                                    Text(pkg.localizedPriceString)
                                        .font(.headline.monospacedDigit())
                                }
                                .foregroundStyle(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(ChromaticlyColor.cobaltAccent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        AlabasterCard {
                            VStack(spacing: 8) {
                                Text("Grade 5 Pass · £24.99 one-time")
                                    .font(.headline)
                                Text("3-Month Exam Sprint · £14.99")
                                    .font(.subheadline)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }

                    Button("Restore purchases") {
                        Task { await restore() }
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)

                    Text("Chromaticly is an independent study tool and is not affiliated with or endorsed by ABRSM.")
                        .font(.caption2)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .navigationTitle("Upgrade")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
            .task {
                await loadOfferings()
            }
        }
    }

    private func featureRow(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(ChromaticlyColor.sageMastery)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)
        }
    }

    private func loadOfferings() async {
        guard RevenueCatConfig.apiKey != nil else { return }
        isLoading = true
        defer { isLoading = false }
        offerings = try? await Purchases.shared.offerings()
    }

    private func purchase(_ package: Package) {
        Task {
            if let result = try? await Purchases.shared.purchase(package: package),
               result.customerInfo.entitlements[RevenueCatConfig.entitlementID]?.isActive == true {
                appState.isGrade5Unlocked = true
                dismiss()
            }
        }
    }

    private func restore() async {
        guard RevenueCatConfig.apiKey != nil else { return }
        if let info = try? await Purchases.shared.restorePurchases(),
           info.entitlements[RevenueCatConfig.entitlementID]?.isActive == true {
            appState.isGrade5Unlocked = true
            dismiss()
        }
    }
}
