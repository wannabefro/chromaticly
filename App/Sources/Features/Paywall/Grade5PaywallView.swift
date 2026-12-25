import NotationKit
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
    @State private var selectedFallbackTier: FallbackTier = .lifetime
    @State private var isLoading = false

    private enum FallbackTier {
        case lifetime
        case sprint
    }

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ChromaticlySpacing.sectionGap) {
                    VStack(spacing: 10) {
                        ClefMedallion(glyph: SMuFLGlyph.gClef, size: 58)
                        Text("Grades 1–5 Lifetime Pass")
                            .font(.system(.title2, design: .serif, weight: .bold))
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Text("Less than one £40/hr private theory lesson.")
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 4)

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
                        VStack(spacing: 12) {
                            planCard(
                                title: "Lifetime Pass",
                                price: "£24.99",
                                priceNote: "one-time",
                                subtitle: "All Grades 1–5 · Share with up to 5 family members",
                                badge: "MOST POPULAR · FAMILY SHARING",
                                isSelected: selectedFallbackTier == .lifetime
                            ) {
                                selectedFallbackTier = .lifetime
                            }

                            planCard(
                                title: "3-Month Exam Sprint",
                                price: "£14.99",
                                priceNote: "once",
                                subtitle: "Focused pre-exam prep · No auto-renewal",
                                badge: nil,
                                isSelected: selectedFallbackTier == .sprint
                            ) {
                                selectedFallbackTier = .sprint
                            }
                        }
                    }

                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 10) {
                            featureRow("All Grades 1–5 topics & targeted refreshers")
                            featureRow("Unlimited 75-mark timed mock papers")
                            featureRow("Interactive Clef, Transposition & Meter Labs")
                            featureRow("Zero ads · Zero cross-app tracking")
                        }
                    }

                    if offerings?.current == nil {
                        Button(selectedFallbackTier == .lifetime
                               ? "Unlock Lifetime Pass — £24.99"
                               : "Start 3-Month Sprint — £14.99") {
                            Task { await loadOfferings() }
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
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
            .navigationBarTitleDisplayMode(.inline)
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

    private func planCard(
        title: String,
        price: String,
        priceNote: String,
        subtitle: String,
        badge: String?,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                if let badge {
                    Text(badge)
                        .font(.caption2.weight(.bold))
                        .tracking(0.6)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(ChromaticlyColor.cobaltAccent, in: Capsule())
                }
                HStack(alignment: .firstTextBaseline) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(price)
                            .font(.headline.monospacedDigit().bold())
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Text(priceNote)
                            .font(.caption2)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                    }
                    Image(systemName: isSelected ? ChromaticlyIcon.masteryCheck : ChromaticlyIcon.optionUnselected)
                        .foregroundStyle(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline)
                        .padding(.leading, 4)
                }
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .multilineTextAlignment(.leading)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline, lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func featureRow(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: ChromaticlyIcon.masteryCheck)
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
