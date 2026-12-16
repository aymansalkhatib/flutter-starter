---
paths:
  - "lib/core/theme/**"
  - "lib/core/widgets/**"
---
# Design system

## Tokens (`core/theme/`)

| Token | Use |
|---|---|
| `AppColors` (ThemeExtension) via `context.colors` | every color in widgets |
| `context.textTheme` | every text style (`titleMedium`, `bodySmall`...) |
| `AppSpacing` xxs 4, xs 8, sm 12, md 16, lg 24, xl 32, xxl 48; `screen` | padding, gaps (`Column(spacing:)`) |
| `AppRadius` sm 8 (buttons, inputs), md 12 (cards), lg 16 (dialogs) | corners |
| `AppDurations` fast 150, normal 300, slow 500 ms | animations |
| `AppFonts.forLanguage` | font per script (Almarai / OpenSans) |

Adding a color: a field in `AppColors` + its `light` and `dark` values +
`copyWith` + `lerp`. Never a raw `Color` or `Colors.x` in features [check].

## Component theming

Buttons, inputs, cards, app bars, dialogs, snackbars are styled once in
`AppTheme._build`. Widgets do not style them inline; change the theme.

## Catalog

| Widget | Use |
|---|---|
| `AppButton` | every button: primary, secondary, text; icon; loading |
| `AppTextField` | form fields; password toggle; validation on unfocus |
| `AppSearchField` | search boxes: magnifier, clear button, search key; debounce in the cubit (`Debouncer`), not here |
| `AppOtpField` | one-time codes: paste, SMS autofill, digits only (Arabic ٠-٩ converted), left to right; `obscureText`, `readOnly`, `validator` inside a `Form` |
| `AppNetworkImage` | network images with cache and fade-in; empty URL = plain box; `fallbackAsset`, then `fallbackName` (initials) when missing or broken; `canPreview`: long-press opens it full screen |
| `AppInitialsAvatar` | initials in a circle for people or items without a picture |
| `AppImageViewerDialog` | one image full screen: pinch to zoom, tap or close button to leave |
| `AppLoadingView`, `AppSkeleton` | loading: a spinner, or the real layout shimmering |
| `AppFailureView`, `AppEmptyView` | error and empty states |
| `AppInfiniteScroll`, `AppLoadMoreFooter` | paginated lists (with `PaginationController`) |
| `AppUploadProgress` | upload or download progress: bar, percent, optional cancel |
| `AppMaxWidth` | readable width on tablets and web |
| `AppEntrance` | one-time staggered entrance (splash, onboarding) |
| `AppSnackbar`, `AppConfirmDialog` | feedback, confirmations |

Brand surfaces use `AppColors.brandGradient` and `AppColors.onBrand`;
full-screen media uses `AppColors.mediaBackdrop` and `onMediaBackdrop`.
Images come from `AppImages`, `AppIcons` and `AppAnimations`, generated
by `make assets` from `assets/` (rules: assets.md; a test checks every
path exists).

## Design-system widgets (`core/widgets/app_*.dart`)

- Prefix `App`, one widget per file, named after the file [check].
- Generic and dumb: no cubits, no repositories, no feature imports [check].
  Built-in text comes from `context.l10n` (`common*` keys).
- Small explicit APIs: required data first, enums for variants
  (`AppButtonVariant`), `VoidCallback? onPressed` where null disables.
- Promote a widget here when a second feature needs it; otherwise keep it in
  the feature.

## Text scaling

`App` clamps the system text scale to 0.85-2x once, in
`MaterialApp.builder` (WCAG: text must stay usable at 200%). Feature code never overrides `textScaler`, and never
scales font sizes by screen width.

## RTL and accessibility

Directional geometry only [check]. Icons that point (back, forward, chevrons)
must mirror in RTL (Material icons with `matchTextDirection` do). Minimum
touch target 48x48. Semantics labels on images and icon-only buttons.
