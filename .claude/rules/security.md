# Security (always applies)

- **Secrets**: never in code, `env/*.json` or logs. Anything compiled into
  the app (including `--dart-define` values) can be extracted: real secrets
  stay on the server. Local overrides go in `env/*.local.json` (git-ignored).
- **Tokens**: only `SessionManager` writes them (access and refresh), into
  `SecureStore` (Keychain / Keystore). Never Hive, preferences, or logs.
  Token renewal happens only in `AuthInterceptor` through `PublicApiClient`.
- **Sign-out** wipes the token and `CacheStore` (`SessionManager.end`): no
  user data outlives a session. A fresh install starts signed out even on
  iOS, where Keychain items survive uninstalling (`SessionManager.restore`).
  Android backups are off (`allowBackup="false"`).
- **Personal data in the cache**: cache only what the screen needs. If a
  feature must cache personal data, open an encrypted Hive box
  (`HiveAesCipher`) whose key lives in `SecureStore`.
- **Transport**: HTTPS only. Never override certificate checks or enable
  cleartext traffic. Decide certificate pinning per project (banking,
  health, legal: yes); when required, pin in `createDio` and never return
  `true` from a certificate callback to make an error go away.
- **Logging**: `AppLogger` only; release builds print nothing. Never log
  tokens, passwords, personal data, device or push identifiers yourself.
  The network log (`LOG_HTTP`, debug builds) masks tokens, passwords,
  secrets, codes, PINs, cookies and API keys in headers, bodies, form
  fields and URLs (`LogMasking`); add a key there when your API names a
  secret differently. For unknown errors log the type and the operation;
  pass the error object as `error:` instead of interpolating it.
- **External input**: route parameters from deep links and notification
  payloads are untrusted; validate them before use (an unknown id shows the
  failure or not-found state). Text that other users will see is sanitized
  by the server; the app trims and validates.
- **Navigation**: locations from outside (the post-sign-in `from`, deep
  links, notification payloads) pass `isInternalLocation`. Keep every new
  route private unless it must be public; after a session ends, the next
  sign-in starts at home, never at the previous user's page.
- **Permissions**: request a device permission only in the feature that
  needs it, at the moment of use, with usage descriptions in
  `Info.plist` / `AndroidManifest.xml`.
- **Release**: `make build-apk` / `build-aab` / `build-ios` obfuscate and
  split debug info. Android signing reads `android/key.properties`
  (git-ignored); keystores are never committed.
- **Third-party sessions**: a push token is registered with the backend
  only after sign-in and removed on every sign-out path (including a 401).
  Social sign-in ID tokens go to the backend at once; never cache or decode
  them in the app.
- **Dependencies**: add a package only when it earns its place (maintained,
  verified publisher, minimal permissions); versions are locked by
  `pubspec.lock`.
- Never weaken a lint, a rule of `tool/check_structure.dart` or a test to
  get green: fix the code, or ask.
