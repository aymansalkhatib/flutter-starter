---
name: add-google-sign-in
description: Add "Continue with Google" to the sign-in screen with `make integrate name=google-sign-in` (google_sign_in 7), then guide the Google Cloud OAuth setup, the iOS keys, the backend token exchange and Apple's Sign in with Apple requirement. Use when asked for Google login, Google sign-in, or social sign-in.
argument-hint: "[backend endpoint for the Google ID token]"
---

# Sign in with Google

## How it works

```
SignInGoogleButton → SignInCubit.signInWithGoogle() → SignInWithGoogleUseCase
  → GoogleAuthRepositoryImpl:
      GoogleIdentityRemoteDataSource.requestIdToken()   (Google's picker; null = cancelled)
      GoogleAuthRemoteDataSource.signIn(idToken)        (POST to your backend)
      SessionManager.start(tokens)                      (the router leaves sign-in)
```
The backend verifies the ID token with Google and returns the app's own
session tokens; the app never stores or decodes the Google token.

## What the installer adds

`make integrate name=google-sign-in`: the package, the two data sources,
repository, use case, button, a repository test, the cubit method, DI
registrations, the button under "Sign in", `GOOGLE_SERVER_CLIENT_ID` in
`env/*.json`, and the ARB key `signInWithGoogle`.

## Steps

1. `make integrate name=google-sign-in`, `make gen`, `make check` (only
   the endpoint `TODO(scaffold)` remains).
2. Google Cloud console > APIs & Services > Credentials (with the user):
   - OAuth client **Web application**: its id goes in
     `GOOGLE_SERVER_CLIENT_ID` (env files) and on the backend.
   - OAuth client **Android**: the `applicationId` and the SHA-1 of every
     signing key (`cd android && ./gradlew signingReport`: debug and
     release; add the Play App Signing key after the first upload).
   - OAuth client **iOS**: the bundle id. In `ios/Runner/Info.plist` add
     `GIDClientID` (the iOS client id) and a `CFBundleURLTypes` entry whose
     scheme is the reversed client id (`com.googleusercontent.apps.…`).
3. Backend: an endpoint that verifies the ID token (audience = the Web
   client id) and returns `accessToken` and `refreshToken`. Put its path in
   `google_auth_remote_data_source.dart` and delete the TODO.
4. Run on a device or an emulator with Google Play; sign in; cancel once
   to see that nothing breaks.

## Apple requirement (iOS)

App Store guideline 4.8: an app that offers sign-in with Google must also
offer **Sign in with Apple** (with few exceptions). Add `sign_in_with_apple`,
the "Sign In with Apple" capability in Xcode, and a mirror of this flow
(`AppleIdentityRemoteDataSource` → backend → session). Show the Apple
button only on iOS (`defaultTargetPlatform == TargetPlatform.iOS`).

## Rules

- Never cache, log or decode the ID token; send it to the backend at once.
- Cancelling the picker is not an error: the form goes back to idle.
- Sign-out: to show the account picker again next time, call
  `GoogleIdentityRemoteDataSource.signOut()` from `AuthRepositoryImpl.signOut`.

## Troubleshooting

- Android `canceled`/`unknownError` right away: SHA-1 missing in the
  Android OAuth client, or the device has no Google Play services.
- `idToken` is null: `GOOGLE_SERVER_CLIENT_ID` is empty or not a Web client.
- iOS crash on tap: `GIDClientID` or the URL scheme is missing.
