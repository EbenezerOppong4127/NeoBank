# NeoBanks

A modern digital banking app built with Flutter, following Clean Architecture principles. NeoBanks lets a user open checking and savings accounts, move money between them or send it to an external recipient, top up a balance, and review a full transaction ledger with spending insights — as a native mobile app, a desktop app, or an installable Progressive Web App (PWA).

## Table of Contents

- [Overview](#overview)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Features](#features)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Demo Credentials](#demo-credentials)
- [Deployment](#deployment)
- [Team Presentation Guide](#team-presentation-guide)

## Overview

NeoBanks is a full-stack banking demo split into two independently deployable pieces:

- **Client** — a Flutter app (Android, iOS, Windows, and Web/PWA) built with Clean Architecture and GetX for state management.
- **API** — a single-file PHP REST API backed by MySQL, handling authentication, account balances, and transaction records with atomic, transaction-safe operations.

The two communicate exclusively over HTTP/JSON, so the client has no direct database dependency — any backend that implements the same contract could replace it.

## Tech Stack

| Layer | Technology |
|---|---|
| Client framework | Flutter (Dart) |
| State management | GetX |
| HTTP client | `package:http` |
| Secure session storage | `flutter_secure_storage` |
| Backend | PHP (PDO/MySQL) |
| Database | MySQL (InnoDB) |
| Hosting | Apache on Ubuntu, served as a PWA under `/neobank/` |

## Architecture

The client follows **Clean Architecture**, split into three layers:

```
lib/
├── domain/          # Entities, repository interfaces, usecases — no framework or IO dependencies
├── data/             # Repository implementations, remote API client
└── presentation/     # Pages, GetX controllers, widgets
```

- **Domain** defines *what* the app does (`AuthRepository`, `AccountRepository`, `TransactionRepository` interfaces; usecases like `LoginUser`, `TransferFunds`, `TopUpAccount`) without knowing *how*.
- **Data** implements those interfaces against the REST API (`AuthRepositoryImpl`, `AccountRepositoryImpl`, `TransactionRepositoryImpl` in `lib/data/repositories/`, talking to `lib/data/datasources/remote/api_client.dart`).
- **Presentation** never talks to the API directly — it only calls usecases through GetX controllers (`AuthController`, `AccountController`, `LedgerController`).

This separation means the backend was swapped once already (from on-device SQLite to a remote REST API) without changing a single screen or controller — only the `data` layer implementations changed.

## Features

- **Authentication** — register, login, logout, change password, persistent session via a bearer token stored in secure storage.
- **Accounts** — checking and savings accounts, created automatically on registration.
- **Transfers** — move money between your own accounts, or send to an external recipient by name and account number, with a simulated processing fee and settlement time.
- **Top-up** — add funds to any account.
- **Ledger** — full transaction history, grouped by date, with credit/debit indicators.
- **Insights** — spending breakdown by category (donut chart), monthly budget tracking with a progress bar.
- **PWA install prompt** — a native "Install app" button on the landing page and in Settings, wired to the browser's `beforeinstallprompt` event.
- **Custom app icon & branding** across Android, iOS, and Web.

## Project Structure

```
lib/
├── core/
│   ├── constants/           # Colors, text styles
│   └── utils/                # PWA install bridge (web-only via conditional import)
├── domain/
│   ├── entities/              # User, Account, Transaction
│   ├── repositories/          # Abstract repository contracts
│   └── usecases/              # RegisterUser, LoginUser, TransferFunds, TopUpAccount, ...
├── data/
│   ├── datasources/remote/    # ApiClient (HTTP wrapper, bearer token injection)
│   └── repositories/          # REST-backed repository implementations
└── presentation/
    ├── bindings/               # GetX dependency injection
    ├── controllers/            # AuthController, AccountController, LedgerController, NavController
    ├── pages/                  # Landing, auth, and shell (Dashboard, Ledger, Insights, Transfer, Profile/More)
    └── widgets/                 # Shared UI components (PremiumButton, PwaInstallButton, ...)
```

## Getting Started

### Prerequisites

- Flutter SDK (channel stable)
- A running MySQL instance and PHP (e.g. via WAMP/XAMPP for local development)

### 1. Set up the backend

1. Create the `neobank_db` database and its four tables (`users`, `accounts`, `transactions`, `auth_tokens`) — see the schema in `api.php`'s companion setup notes or ask a teammate for the SQL script.
2. Place `api.php` in your local web server root (e.g. `C:\wamp64\www\neobank\api.php`).
3. Update the `DB_USER` / `DB_PASS` constants at the top of `api.php` to match your MySQL credentials.

### 2. Point the client at your API

Edit `lib/data/datasources/remote/api_client.dart` and set `apiBaseUrl` to your local API URL (e.g. `http://localhost/neobank/api.php`).

### 3. Run the app

```bash
flutter pub get
flutter run -d chrome     # or any connected device
```

### 4. Build for production (PWA)

```bash
flutter build web --release --base-href /neobank/
```

Deploy the contents of `build/web/` to your web server under the matching subpath, and switch `apiBaseUrl` to the production API URL before building.

## Demo Credentials

```
Email:    demo@neobank.test
Password: Test1234
```

The demo account is pre-seeded with a checking account, a savings account, and 13 days of realistic transaction history so every screen — Dashboard, Ledger, and Insights — has content to show.

## Deployment

- **Client**: built as a PWA (`flutter build web --release --base-href /neobank/`) and served over HTTPS from Apache — HTTPS is required for the browser to offer PWA installation.
- **API**: a single PHP file, deployed as-is to the server's document root; no build step required.
- **Database**: schema and demo data are mirrored between local (WAMP) and production MySQL instances.

## Team Presentation Guide

This project is presented by three team members, each covering a full vertical slice so every presenter can demonstrate 100% working functionality independently.

### Person 1 — Architecture & Flutter Frontend

- Clean Architecture: the three layers (`domain`, `data`, `presentation`) and why this separation matters — proven live by swapping the entire backend (SQLite → REST API) without touching any UI code.
- Domain layer: entities, repository interfaces, usecases.
- State management with GetX: reactive controllers, `Obx()`, `RxList`/`RxBool`.
- Design system: premium serif typography, gold/ink color palette, reusable components.
- Navigation: `AppShell`, animated bottom navigation, five tabs.
- **Demo**: full user journey — landing page → login → dashboard → navigating all tabs.

**Key files**: `lib/domain/`, `lib/presentation/controllers/`, `lib/presentation/pages/shell/app_shell.dart`, `lib/core/constants/`

### Person 2 — Backend API & Database

- REST API in PHP (`api.php`, single file): action-based routing, all endpoints (register, login, logout, currentUser, changePassword, accounts, transfer, transferExternal, topUp, transactions).
- Token-based authentication: secure random token generation, storage in `auth_tokens`, validation via `Authorization: Bearer` header.
- Password security: bcrypt hashing (`password_hash`/`password_verify`) instead of unsalted SHA-256 — why this matters for a banking app.
- MySQL schema: four tables, foreign keys, InnoDB engine (vs. MyISAM — transaction and constraint support).
- Atomic transactions: `beginTransaction()`/`commit()`/`rollBack()` on transfers — critical for balance consistency.
- Pessimistic locking (`SELECT ... FOR UPDATE`) to prevent race conditions on concurrent transfers.
- **Demo**: call the API directly (Postman/PowerShell), show a login followed by an authenticated `accounts` call, inspect the MySQL database live.

**Key files**: `api.php`, the four-table MySQL schema.

### Person 3 — Business Features, Deployment & PWA

- Banking features: internal/external transfers with simulated fee and ETA, top-up, and the Insights tab (category breakdown via a hand-drawn `CustomPainter` donut chart, monthly budget tracking).
- PWA deployment: what a PWA is, the manifest, installable icon set, the `flutter build web` pipeline, Apache hosting under a subpath, and why HTTPS is required for installability.
- Application security: `flutter_secure_storage` for the session token; a real-world example of responding to an intrusion attempt on the production server.
- **Demo**: open the app on a phone via the production URL, install it as a PWA, perform a live transfer, and show the Insights tab update in real time.

**Key files**: `web/manifest.json`, `lib/presentation/pages/shell/insights_page.dart`, `lib/presentation/pages/shell/transfer_page.dart`, `lib/presentation/widgets/pwa_install_button.dart`.

### Presentation Tips

- Each presenter can open the app on their own device simultaneously to demo their part independently.
- Suggested flow: Architecture/UI → API/data ("what happens when you tap Login") → advanced features + where it runs in production.
- If asked "why PHP/MySQL instead of Firebase?" — it demonstrates end-to-end ownership (custom API, raw SQL, security) rather than delegating to a managed service.
