---
name: add-push-notifications
description: Add Firebase push notifications (FCM) with `make integrate name=push-notifications`, then guide the Firebase/APNs console setup, the backend device endpoint and notification deep links. Use when asked for push notifications, FCM, Firebase messaging, or notifications that open a screen.
argument-hint: "[backend endpoint, screens notifications should open]"
---

# Push notifications (Firebase Cloud Messaging)

## What the installer adds

`make integrate name=push-notifications`

| Piece | Where | Role |
|---|---|---|
| `PushService` + `FirebasePushService` | `lib/core/push/` | FCM, and a local notification for foreground messages on Android |
| `PushCoordinator` | `lib/app/push/` | registers this app instance while signed in, unregisters it when the session ends (sign-out or 401), opens `data.route` on tap |
| `notifications` feature | `lib/features/notifications/` | `RegisterDeviceUseCase`: sends the installation id to the backend |
| Android | `AndroidManifest.xml`, `build.gradle.kts` | `POST_NOTIFICATIONS`, default channel `general`, registration by installation id, core library desugaring |
| iOS | `Info.plist` | `UIBackgroundModes: remote-notification`, `FirebaseMessagingInstallationIdEnabled` |
| Test | `test/app/push/push_coordinator_test.dart` | register once, unregister on sign-out, safe routes |

**Registration model (firebase_messaging 17):** the app registers by
Firebase Installation ID (FID): `register()` then `onRegistered` gives the
id for the backend; `unregister()` stops delivery. The old token API
(`getToken`, `deleteToken`) is deprecated and turned off by this setting.

Until Firebase is configured the app runs normally and logs "Push disabled".

## Steps

1. Install and verify: `make integrate name=push-notifications`, `make gen`,
   `make check`. Only the endpoint `TODO(scaffold)` remains.
2. Console work (needs the user's accounts; walk them through it):
   - Firebase project with an Android app (the `applicationId`) and an iOS
     app (the bundle id).
   - `dart pub global activate flutterfire_cli`, then `flutterfire
     configure` (writes the config files and applies the Google Services
     Gradle plugin). Without the CLI: `google-services.json` in
     `android/app/`, `GoogleService-Info.plist` in `ios/Runner/` (add it to
     the Runner target), and the plugin
     `id("com.google.gms.google-services")` in both Gradle files.
   - If `flutterfire` generated `lib/firebase_options.dart`, pass
     `options: DefaultFirebaseOptions.currentPlatform` to both
     `Firebase.initializeApp()` calls in `firebase_push_service.dart`.
   - iOS: Xcode > Signing & Capabilities > Push Notifications, and
     Background Modes > Remote notifications; upload an APNs key (.p8) in
     Firebase > Project settings > Cloud Messaging.
3. Backend: set the device endpoint in `devices_remote_data_source.dart`
   and delete the TODO. The server stores installation ids per user and
   sends with FCM direct-send to the installation id (check the current
   Firebase Admin SDK docs for its exact call), with
   `notification: {title, body}` and `data: {route: "/products/3"}`.
4. Verify on a real device: sign in, send a test message from Firebase >
   Messaging, check the foreground banner, then tap a notification with the
   app in the background and from a cold start.

## Rules

- Never log the installation id: it identifies the device.
- The app instance is registered only while signed in; `PushCoordinator`
  unregisters it on every session end, a 401 included.
- `data.route` opens only in-app locations (`isInternalLocation`); private
  routes still require a session (router guard).
- The background handler is top-level with `@pragma('vm:entry-point')` and
  uses no app state.
- Android 13+ asks for permission at sign-in. To ask at a better moment,
  remove `requestPermission()` from `PushCoordinator.sync` and call it from
  the screen that explains the value of notifications.
- The small icon is `@drawable/ic_launcher_monochrome` (from `make icons`):
  keep it white on transparency.

## Troubleshooting

- "Push disabled: Firebase is not configured": config files missing or the
  Google Services plugin not applied.
- Foreground messages not shown on Android: the channel id must be
  `general` in both `FirebasePushService` and the manifest.
- iOS: test on a real device; simulators need Apple silicon and a recent
  Xcode, and APNs must be configured.
