---
name: start-project
description: Turn this starter into a real app in one guided pass - rename it, configure environments and the API, keep or remove each demo feature cleanly, brand it, and verify the build.
argument-hint: <package_name> "<English name>" <com.company.app>
disable-model-invocation: true
---

# Start a new app from the starter: $ARGUMENTS

## 1. Interview (one message, then wait)

- Names: package (snake_case), English and Arabic display names,
  application id.
- API: base URL for dev and prod; authentication (token login like the
  demo, another scheme, or none).
- Demo features to keep: `auth` (sign-in with refresh tokens), `products`
  (paginated catalog and search on dummyjson.com, the reference
  implementation), `settings` (theme, language, sign-out), `splash`.
- Brand: primary colors (light/dark), logo and app icon artwork.
- Integrations: Google sign-in, push notifications, phone OTP sign-in,
  media upload, Device Preview (`make integrate` lists them).

## 2. Rename

Follow `.claude/skills/rename-project/SKILL.md` with the answers.

## 3. Environments

`env/dev.json`, `env/prod.json`: set `API_BASE_URL`. Remove
`DEMO_USERNAME`/`DEMO_PASSWORD` from `env/dev.json`, `Env` and the prefill
in `sign_in_form.dart` unless the user wants demo credentials. Secrets never
go in these files.

## 4. Remove what is not kept

- **products** (demo catalog and search on dummyjson.com): delete
  `lib/features/products/` and `test/features/products/`, the product
  fixtures, its DI call, its routes (`ProductsRoute`, `ProductDetailsRoute`,
  `ProductsSearchRoute`), its ARB keys (`products*`, including
  `productsSearch*`) and its steps in `integration_test/app_smoke_test.dart`.
  Keep `PaginationController` and the event transformers (core): the next
  list and search will use them. Scaffold the
  first real feature with `/new-feature`, make it the `/` route, and keep
  `_home` (app_router.dart), `SplashListener` and `NotFoundBody` pointing at
  the new home route.
- **auth**: adapt `AuthRemoteDataSource` and `AuthTokensModel` (access and
  refresh token) to the real login and refresh endpoints; `AuthInterceptor`
  already renews tokens. An API without refresh tokens: return no refresh
  token and the session ends on the first 401. Without auth, delete
  the feature, the sign-in route and the guard's sign-in branch, and make
  every route public.
- **splash** / **settings**: delete the folders, DI calls and routes when
  not wanted; settings' sign-out depends on auth.

## 5. Brand

- Colors: `AppColors.light` / `AppColors.dark`, `AppColors.brandGradient`,
  and the same first color in `flutter_native_splash.yaml`.
- Artwork: replace the PNGs in `assets/branding/` (same names and sizes,
  described in `flutter_launcher_icons.yaml` and
  `flutter_native_splash.yaml`) and `assets/images/logo_mark.png`, then
  `make icons`, `make splash` and `make assets`. Other images follow
  `.claude/rules/assets.md` (folders, snake_case names, size limit).

## 5b. Integrations

Install what the app needs (`make integrate name=<id>`), then follow each
`/add-<id>` skill for the console and backend steps.

## 6. Verify and hand over

`make gen`, `make check`,
`flutter --no-version-check build apk --debug --dart-define-from-file=env/dev.json`.
Update `README.md`. Report what was removed, what was configured, and the
next steps.
