import NotationKit
import RevenueCat
import SwiftUI

public struct Grade5PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    @State private var offering: Offering?
    @State private var selectedPackageID: String?
    @State private var isLoading = false
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var statusMessage: StatusMessage?

    private struct StatusMessage: Equatable {
        enum Tone { case info, error }
        let tone: Tone
        let text: String
    }

    public init() {}

    private var orderedPackages: [Package] {
        guard let available = offering?.availablePackages else { return [] }
        return available.sorted { lhs, rhs in
            let lLife = isLifetimePackage(lhs)
            let rLife = isLifetimePackage(rhs)
            if lLife != rLife { return lLife }
            return lhs.identifier < rhs.identifier
        }
    }

    private var selectedPackage: Package? {
        if let selectedPackageID,
           let match = orderedPackages.first(where: { $0.identifier == selectedPackageID }) {
            return match
        }
        return orderedPackages.first
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ChromaticlySpacing.sectionGap) {
                    VStack(spacing: 10) {
                        ClefMedallion(glyph: SMuFLGlyph.gClef, size: 58)
                        Text("Grades 1–5 Pass")
                            .font(.system(.title2, design: .serif, weight: .bold))
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Text("Pay once, with zero subscriptions or auto-renewals for Grades 1–5.")
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 4)

                    if let statusMessage {
                        statusBanner(statusMessage)
                    }

                    if appState.isGrade5Unlocked {
                        AlabasterCard {
                            HStack(spacing: 10) {
                                Image(systemName: ChromaticlyIcon.unlockedSeal)
                                    .font(.title3)
                                    .foregroundStyle(ChromaticlyColor.sageMastery)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Grades 1–5 Pass is active")
                                        .font(.headline)
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    Text("You already have full access to all Grades 1–5 lessons, labs, and mock exams.")
                                        .font(.caption)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                }
                            }
                        }
                    } else if isLoading {
                        AlabasterCard {
                            HStack(spacing: 12) {
                                ProgressView()
                                Text("Loading options…")
                                    .font(.subheadline)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 8)
                        }
                    } else if !orderedPackages.isEmpty {
                        VStack(spacing: 12) {
                            ForEach(orderedPackages) { pkg in
                                let lifetime = isLifetimePackage(pkg)
                                let sprint = isSprintPackage(pkg)
                                planCard(
                                    title: pkg.storeProduct.localizedTitle,
                                    price: pkg.localizedPriceString,
                                    priceNote: lifetime ? "one-time" : (sprint ? "3 months · no auto-renewal" : "one-time"),
                                    subtitle: pkg.storeProduct.localizedDescription.isEmpty
                                        ? (lifetime
                                           ? "All Grades 1–5 · Share with up to 5 family members"
                                           : "Focused pre-exam prep · No auto-renewal")
                                        : pkg.storeProduct.localizedDescription,
                                    badge: lifetime ? "Family Sharing · Best value" : nil,
                                    isSelected: selectedPackage?.identifier == pkg.identifier
                                ) {
                                    ChromaticlyHaptics.tap()
                                    selectedPackageID = pkg.identifier
                                }
                            }
                        }
                    } else {
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(RevenueCatConfig.isConfigured
                                     ? "Couldn't load App Store pricing right now. Check your connection and try again."
                                     : "In-app purchases aren't available right now. Please try again later.")
                                    .font(.subheadline)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                Text("If you already unlocked Grades 1–5 on this Apple Account, tap Restore purchases below.")
                                    .font(.caption)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                        }
                    }

                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 10) {
                            featureRow("All Grades 1–5 lessons, drills & targeted refreshers")
                            featureRow("Unlimited full & mini timed mock papers")
                            featureRow("Interactive Clef, Transposition & Metre Labs")
                            featureRow("Zero ads · Zero cross-app tracking")
                        }
                    }

                    if appState.isGrade5Unlocked {
                        Button("Done") { dismiss() }
                            .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    } else if let selected = selectedPackage {
                        Button {
                            Task { await purchase(selected) }
                        } label: {
                            if isPurchasing {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Unlock now — \(selected.localizedPriceString)")
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                        .disabled(isPurchasing || isRestoring)
                    } else if !isLoading {
                        Button("Try again") {
                            Task { await loadOfferings() }
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                        .disabled(isRestoring)
                    }

                    Button {
                        Task { await restore() }
                    } label: {
                        HStack(spacing: 6) {
                            if isRestoring {
                                ProgressView()
                                    .controlSize(.small)
                            }
                            Text("Restore purchases")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(isPurchasing || isRestoring)

                    HStack(spacing: 16) {
                        Link("Privacy Policy", destination: RevenueCatConfig.privacyPolicyURL)
                            .frame(minHeight: 44)
                        Link("Terms", destination: RevenueCatConfig.termsURL)
                            .frame(minHeight: 44)
                        Link("Support", destination: RevenueCatConfig.supportURL)
                            .frame(minHeight: 44)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)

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
            .onChange(of: appState.isGrade5Unlocked) { _, unlocked in
                if unlocked {
                    dismiss()
                }
            }
        }
    }

    private func isLifetimePackage(_ pkg: Package) -> Bool {
        pkg.packageType == .lifetime || pkg.storeProduct.productIdentifier == RevenueCatConfig.lifetimeProductID
    }

    private func isSprintPackage(_ pkg: Package) -> Bool {
        pkg.storeProduct.productIdentifier == RevenueCatConfig.sprintProductID
    }

    private func statusBanner(_ message: StatusMessage) -> some View {
        let tint = message.tone == .error ? ChromaticlyColor.coralError : ChromaticlyColor.amberAttention
        return HStack(alignment: .top, spacing: 8) {
            Image(systemName: message.tone == .error ? "exclamationmark.circle.fill" : "clock.fill")
                .foregroundStyle(tint)
                .padding(.top, 2)
            Text(message.text)
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(tint.opacity(0.32), lineWidth: 1)
        )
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
                        .multilineTextAlignment(.leading)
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
        guard RevenueCatConfig.isConfigured else {
            offering = nil
            return
        }
        isLoading = true
        statusMessage = nil
        defer { isLoading = false }
        let loaded = await RevenueCatService.fetchCurrentOffering()
        offering = loaded
        if selectedPackageID == nil {
            selectedPackageID = orderedPackages.first?.identifier
        }
    }

    private func purchase(_ package: Package) async {
        isPurchasing = true
        statusMessage = nil
        defer { isPurchasing = false }
        switch await RevenueCatService.purchase(package) {
        case .unlocked:
            appState.applyVerifiedEntitlement(true)
            dismiss()
        case .cancelled:
            break
        case .pendingApproval:
            statusMessage = StatusMessage(
                tone: .info,
                text: "Waiting for parent approval. Chromaticly will unlock automatically once approved."
            )
        case .noActiveEntitlement:
            statusMessage = StatusMessage(
                tone: .info,
                text: "Purchase completed, but access isn't active yet. Try Restore purchases in a moment."
            )
        case .notConfigured:
            statusMessage = StatusMessage(
                tone: .info,
                text: "In-app purchases aren't available right now. Please try again later."
            )
        case .failed(let message):
            statusMessage = StatusMessage(tone: .error, text: message)
        }
    }

    private func restore() async {
        isRestoring = true
        statusMessage = nil
        defer { isRestoring = false }
        switch await RevenueCatService.restore() {
        case .unlocked:
            appState.applyVerifiedEntitlement(true)
            dismiss()
        case .noActiveEntitlement:
            statusMessage = StatusMessage(
                tone: .info,
                text: "No active Grades 1–5 Pass found on this Apple Account."
            )
        case .notConfigured:
            statusMessage = StatusMessage(
                tone: .info,
                text: "In-app purchases aren't available right now. Please try again later."
            )
        case .failed(let message):
            statusMessage = StatusMessage(tone: .error, text: message)
        case .cancelled, .pendingApproval:
            break
        }
    }
}
