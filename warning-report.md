# Rivulet Warning Report — Final State

Last updated: 2026-12-23 (session 6). Supersedes all earlier drafts of this file.

## Verdict

| Scheme | Warnings before | Warnings now | Build |
|---|---|---|---|
| `Rivulet` (tvOS) | 106 pathed + 4 `<unknown>:0` | **1** (confirmed compiler bug) | ✅ succeeds |
| `Rivulet iOS` | (same shared sources) | **3** (1 shared compiler bug + 2 SwiftUI-context type-checker quirk) | ✅ succeeds |
| `Rivulet Mac` | 16 (5 closure-box + 2 concurrency-annotation + 9 deprecation/quirk) | **5** (1 shared compiler bug + 4 type-checker quirks, all the same class as iOS's) | ✅ succeeds |

All three builds verified with `clean build` on Xcode 27 (tvOS Simulator; generic iOS Simulator destination; macOS arm64).

## The 3 remaining warnings — both are compiler bugs, not source defects

### 1. `RivuletCore/Models/Plex/PlexMetadata.swift:387:25` (tvOS + iOS)
`'nonisolated' cannot be applied to mutable stored properties` on the `@PlexLenientInt var childCount: Int?` wrapper.
Confirmed Swift compiler bug: [swiftlang/swift#81962](https://github.com/swiftlang/swift/issues/81962) (circular diagnostics, swiftlang/swift#88709). Five annotation variants were tried; every combination yields exactly one warning that merely moves between compile passes (pathed vs `<unknown>:0`). The current form is the cleanest: `nonisolated struct PlexLenientInt` + plain `@PlexLenientInt`. Will disappear on a compiler update or when the project flips to Swift 6 language mode and the bug is fixed.

### 2–3. `RivuletiOS/Photos/IOSPhotoLibraryView.swift:43:86` + `IOSPhotoMapView.swift:76:64` (iOS only)
`converting non-Sendable function value to '@MainActor @Sendable () -> ...' may introduce data races` on the `memory.source(over:)` call.
Type-checker quirk: the diagnostic prints a `@MainActor @Sendable` target type that **exists nowhere in the source** (the `PhotoListing.Source` typealias carries no `@Sendable`), and the identical expression in the tvOS `PhotoLibraryViewController.swift:57` warns in neither target. Explicit type annotations at the call sites do not silence it. Left as-is.

## What was fixed (106 → 1)

- **`nonisolated` annotations** on pure helpers: video track ratio statics, `PlexPartKey.split`, `PlexUserRating`, `ContentAdvisory.Topic`, TMDB image path pickers, `JellyfinMediaMapper`, provider `baseURL`s, header builders, score structs, `MediaPerson`, `SubtitlePick`, `LibraryGenre`, and more.
- **Stale `await` removal** before `self.map(...)` in both YearInReview files.
- **Sendable closure captures**: `[weak self]` added to `Task { @MainActor ... }` capture lists (PlexDataStore, MusicLibraryViewController, ThemeBackdrop); let-snapshots in TitleCopies / MediaDetailChromeView / ProviderPlayer; `MainActor.assumeIsolated` wraps for genuinely main-bound closures (UPVM notification handlers, KVO, telemetry phase hook, etc.).
- **`UIScreen.main.bounds` in models** replaced by `Rivulet/Services/ScreenContext.swift` (new file).
- **Deprecated/dead API**: `supplementaryContentInsetsReference` replaces `supplementariesFollowContentInsets`; dead `contentEdgeInsets` line removed from `SkipPillButton` (low visual risk — the button has an explicit width constraint and the insets were symmetric).
- **`@Entry` closure warnings (4)**: fixed with the `IOSAction` closure-box type (`RivuletiOS/Shell/IOSAction.swift`, new file) replacing closure-typed `@Entry` stored properties.
- **Equatable-conformance `<unknown>:0` warnings (4)**: fixed by marking value-type structs/enums `nonisolated`.

## Tests

Full tvOS suite passes except four timing-sensitive classes (`HeroThemeVideoTests`, `ThemeBackdropTests`, `ProviderPlayerReportingTests`, `PlaybackReloadPositionTests`) that fail under full parallel-execution load **identically on the pre-change baseline (HEAD)** — verified by running the same full suite in a worktree at HEAD. All four classes pass in isolation on the current tree. No regressions were introduced by the warning fixes.

## Mac scheme fixes (16 → 5)

- **`@Entry` closure closures (5 declarations)**: fixed with the `MacAction` closure-box type (`RivuletMac/Shell/MacAction.swift`, new file) — same pattern as iOS's `IOSAction`. Generic identity-compared closure box; generic types cannot hold `static let` defaults, so defaults are inline `MacAction { _ in }` at declaration sites.
- **Concurrency annotations (2)**: `MacHomeHero.swift` parallax constant and `MacLiveGuideView.viewport(of:)` marked `nonisolated` (static let / static func).
- **macOS-27 deprecations (several)**: `ExtrasLayers.swift` `oneUp()` and `TranscodeStartWatch.swift` `describe()` now branch on `if #available(macOS 27.0, iOS 27.0, tvOS 27.0, *)` — the new async APIs (`connectNode`, `playAudio`, `fetchErrorLog`/`fetchAccessLog`) on 27+, old APIs otherwise. The completion-handler fetches are bridged with `withCheckedContinuation` (they have no usable async form — `NS_SWIFT_ASYNC_NAME` does not surface one for these).
- **Remaining 5 Mac warnings** are all the same non-Sendable type-checker quirk class documented above (2 photo views, 2 `MacNowPlayingExtras`) plus the shared `PlexMetadata.swift:387` compiler bug.

## Notes

- Nothing was committed; the working tree contains all fixes.