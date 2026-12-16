---
paths:
  - "assets/**"
  - "pubspec.yaml"
  - "lib/core/theme/app_assets.dart"
  - "lib/core/theme/app_fonts.dart"
  - "tool/assets.dart"
  - "tool/src/assets.dart"
---
# Assets

Code never spells an asset path: `make assets` turns the files under
`assets/` into constants, and `make structure` checks the folders, names
and sizes (A01-A07, code in `tool/src/assets.dart`).

## Folders

```
assets/
├── images/       pictures in the UI: illustrations, logos, backgrounds   → AppImages
│   ├── 2.0x/     optional sharper variants, same names (Flutter picks them)
│   └── 3.0x/
├── icons/        small icons Material Icons does not have                → AppIcons
├── animations/   Lottie (.json) and Rive (.riv), once the package is added → AppAnimations
├── fonts/<family_snake>/<Family>-<Weight>.ttf   declared in pubspec, used through AppFonts
└── branding/     sources for make icons and make splash, never bundled
```
Nothing else at the top of `assets/` [A01]; no subfolders inside a bundled
folder except resolution variants [A01].

## Names [A02]

- snake_case ASCII, starting with a letter: `logo_mark.png`,
  `empty_cart.webp`, `onboarding_step_1.png`. Never spaces, dashes, capitals
  or Arabic letters.
- The folder says what kind it is: no `ic_` or `img_` prefixes.
- Name it after what it shows, not where it is used (`empty_cart`, not
  `cart_screen_image`), so another screen can reuse it.
- One file per name in a folder: not `logo.png` and `logo.webp` together.
- Allowed types: images `png jpg jpeg webp gif`; icons `png webp svg` (svg
  needs `flutter_svg`); animations `json riv lottie`; fonts `ttf otf`,
  named `<Family>-<Weight>`: `OpenSans-SemiBold.ttf`.

## Size and density

- Prefer WebP for photos, PNG for flat art with transparency.
- An image over 500 KB fails the check [A04]: resize it to the largest size
  it is shown at (times 3 for phones) and compress it.
- Resolution variants keep the base file's name [A03]:
  `images/logo.png`, `images/2.0x/logo.png`, `images/3.0x/logo.png`.

## Adding an asset

1. Put the file in the right folder with a valid name.
2. `make assets` (also part of `make gen`): regenerates
   `lib/core/theme/app_assets.dart` [A05: out of date fails the check].
   Never edit that file: a hook blocks it.
3. A new bundled folder is declared once under `flutter: assets:` in
   pubspec.yaml (`- assets/icons/`) [A06]; `assets/branding/` never is.
4. Use the constant: `Image.asset(AppImages.emptyCart)`,
   `AppNetworkImage(fallbackAsset: AppImages.placeholder)`. String paths in
   `lib/` fail the check [C08].
5. An asset no code reads fails the check [A07]: use it or delete it.

## Fonts

Fonts are declared one by one in pubspec.yaml (family, weight) and named
by `AppFonts` (one family per script: `arabic`, `latin`). A declared font
file that does not exist fails the check [A06].
