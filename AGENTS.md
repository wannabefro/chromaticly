# Chromaticly — Agent Instructions

Chromaticly is a native Swift / SwiftUI iOS 26+ app preparing candidates for the **ABRSM Grade 5 Online Music Theory** exam (75 marks, 2 hours, 7 objective sections).

## Legal & Brand Rules (Never Violate)
- Brand name: **Chromaticly** (`com.chromaticly.app`).
- Nominative reference only to ABRSM ("Aligned to ABRSM Grade 5 Music Theory"). Never imply endorsement; display a clear non-affiliation disclaimer in onboarding, paywall, and Library/Settings.
- 100% original procedural questions and public-domain classical repertoire (Bach, Mozart, Beethoven, Schubert, Schumann). Never copy copyrighted ABRSM exam papers or workbooks.
- **UK ICO Children's Code & 4+ Age Rating:** Zero ads, zero third-party ad/tracking SDKs, anonymous RevenueCat IDs only, calm weekly consistency goals (no punitive streaks, lives, or energy timers).

## Visual Design System (Source of Truth)
- **Warm Alabaster canvas** (`#F7F6F3`), **pure white opaque cards** (`#FFFFFF`) with hairline dividers.
- **Single primary accent:** Deep Cobalt Blue (`#1E4FD6`).
- **Semantic accents:** Muted Sage Green (mastery floor met), Warm Amber (below-floor section & diagnostic stave highlight ring), Muted Coral (wrong-answer tile).
- **Typography:** Apple SF Pro, sentence-case headings, tabular numerals for scores/timers.
- **Chrome:** Native iOS 26/27 Liquid Glass tab bar (`Today`, `Practice`, `Mocks`, `Library`) and `.glassEffect` tool pills.
- **iPhone Duo / Foldable Support:** All primary layouts use `DuoAdaptiveSplitView` (`#available(iOS 27.1, *)` `ArrangementView(.split)`) and `@Environment(\.horizontalSizeClass)` / `ViewThatFits`. Never branch on `UIScreen.main.bounds` or `UIDevice.current.userInterfaceIdiom`.

## Architecture
- **Deterministic Ground Truth + Tiered AI Narration:** `MusicTheoryCore` computes 100% of musical truth, answers, grading, and `DiagnosticPayload`s. Apple Intelligence (`CoachingEngine`) narrates Socratic hints strictly from ground truth and falls back seamlessly to Tier 3 deterministic templates on unsupported devices (e.g., A16 iPad, under-13 Child Accounts, Screen Time locks).
- **Local SPM Packages** under `Packages/`:
  - `MusicTheoryCore` — Pure Swift symbolic theory engine, Grade 5 procedural generators, 75-mark mock builder, curriculum loader.
  - `StudyEngine` — FSRS-6 (`swift-fsrs`), Exam-Date `R` ramp, confusable-pair interleaver, 7-section Readiness Estimator (`/75`), Foundation Repair routing.
  - `NotationKit` — SwiftUI `Canvas` + CoreText + Bravura SMuFL engraving (SIL OFL 1.1) with diagnostic glow ring and interactive C-clef/dual-staff labs.
  - `AudioKitEngine` — `AVAudioEngine` + `AVAudioUnitSampler` multi-instrument playback, Audiation Lock, and `CoreHaptics` irregular meter pulse.
  - `CoachingEngine` — Tier 1 `FoundationModels` (`@Generable` streaming) + Tier 3 deterministic fallback.
- **Project generation:** `xcodegen generate` from `project.yml` (do not hand-edit `.xcodeproj`). Keep `Chromaticly.xcodeproj` untracked.

## Build & Verification
```bash
xcodegen generate
swift test --package-path Packages/MusicTheoryCore
swift test --package-path Packages/StudyEngine
xcodebuild test -project Chromaticly.xcodeproj -scheme Chromaticly \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max'
```
