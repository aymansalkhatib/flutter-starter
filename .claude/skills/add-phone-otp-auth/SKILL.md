---
name: add-phone-otp-auth
description: Add phone-number sign-in with a one-time SMS code (OTP) using `make integrate name=phone-otp-auth`, two screens built on AppOtpField (paste, SMS autofill, resend countdown), then connect the backend OTP endpoints. Use when asked for OTP, phone login, SMS verification codes or mobile-number sign-in.
argument-hint: "[backend OTP endpoints and body fields]"
---

# Phone sign-in with a one-time code

## The flow

```
Sign-in screen ── "Sign in with your phone number" ──▶ /phone-sign-in
  PhoneSignInCubit.submit(phone) → RequestOtpUseCase (Latin digits, no spaces)
  success → listener pushes /verify-otp (the number travels as route extra)
/verify-otp
  AppOtpField (6 boxes, paste, SMS autofill, always left to right)
  VerifyOtpCubit.verify(code) → VerifyOtpUseCase → SessionManager.start
  success → the router leaves the sign-in flow (guest routes) by itself
  wrong code → the boxes clear and show the server's message
  resend → available after a 60-second countdown
```

## What the installer adds

`make integrate name=phone-otp-auth`: repository, use cases, remote data
source (endpoints marked `TODO(scaffold)`), both screens with their cubits
and widgets, the "Sign in with your phone number" button on the sign-in
screen, the routes as **guest routes** (signed-out only), DI registrations,
ARB keys (English and Arabic) and a cubit test.

## Steps

1. `make integrate name=phone-otp-auth`, `make gen`, `make check` (only the
   endpoint `TODO(scaffold)` remains).
2. Backend: set the two endpoints and their body fields in
   `phone_auth_remote_data_source.dart`; verification must return
   `accessToken` (and `refreshToken`). Delete the TODO.
3. Phone-only apps: remove the username form from the sign-in screen, or
   make `SignInRoute` send users straight to `PhoneSignInRoute`.
4. Test on a device: wrong code, resend after the countdown, paste from the
   SMS, Arabic digits typed on an Arabic keyboard.

## Rules

- Phone numbers and codes are personal data: never log them; the number
  never goes in a URL (route `extra`).
- Normalize before sending (`RequestOtpUseCase.normalize`), validate with
  `Validators.phone`.
- The countdown is a courtesy; the server must rate-limit requests and
  attempts, and expire codes.
- SMS autofill: iOS offers the code from Messages automatically
  (`AutofillHints.oneTimeCode`). Android: the backend can append the app
  hash for the SMS Retriever API; reading SMS needs no permission then.
