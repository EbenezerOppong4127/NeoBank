# NeoBank — App & Access Guide

## About

NeoBank is a Flutter mobile banking app built with a Clean Architecture
(`domain` / `data` / `presentation`) and offline-first local persistence
(SQLite via `sqflite`). It targets a private-banking, editorial visual
identity: ink/gold color palette, serif typography, and animated
premium UI components.

## App flow

1. **Landing page** (`lib/presentation/pages/landing/landing_page.dart`)
   — animated marketing entry screen with "Open your account" and
   "Sign in" call-to-actions.
2. **Register** (`lib/presentation/pages/auth/register_page.dart`)
   — creates a new user and seeds a checking + savings account.
3. **Login** (`lib/presentation/pages/auth/login_page.dart`)
   — authenticates an existing user.
4. **App shell** (`lib/presentation/pages/shell/app_shell.dart`)
   — post-login tab navigation: Dashboard, Ledger, Transfer, Profile.

## Login / account details

- Accounts are created locally on-device — there is no shared backend,
  so credentials only exist on the device that registered them.
- Email is case-insensitive and normalized (trimmed + lowercased) before
  being stored or matched.
- Password rules: minimum 6 characters (`lib/core/utils/validators.dart`).
- Passwords are never stored in plain text — they're hashed with SHA-256
  (`lib/core/utils/password_hasher.dart`) before being written to the
  `users` table.
- On successful login/register, a random session token is generated and
  saved via `flutter_secure_storage` (`SecureStorageService`), along with
  the user id, so the session persists securely on device.
- Signing out (`ProfilePage` → "Sign Out") clears the stored session and
  returns to the login screen.

### Test account

No seed/demo account ships with the app. To try it, use **"Open your
account"** on the landing page to register a new user — this immediately
creates a checking and a savings account with a randomly generated
12-digit account number (masked in the UI, tap the eye icon to reveal).

## Local data storage

| Store | Purpose | Location |
|---|---|---|
| SQLite (`sqflite`) | `users`, `accounts` tables | `DatabaseHelper` (`lib/data/datasources/local/database_helper.dart`) |
| Secure storage (`flutter_secure_storage`) | Session token + user id | `SecureStorageService` (`lib/data/datasources/local/secure_storage_service.dart`) |

## Project structure

```
lib/
  core/          # colors, text styles, theme, validators, hashing utils
  domain/        # entities, repository interfaces, use cases
  data/          # models, local datasources, repository implementation
  presentation/  # controllers (GetX), pages, reusable widgets
```

State management: [GetX](https://pub.dev/packages/get) — controllers are
registered via `InitialBinding` and injected with `Get.put` / `Get.lazyPut`.

## Running the app

```
flutter pub get
flutter run
```

## Running tests

```
flutter test
```
