# Changes

## Bottom navigation fix and redesign

- Fixed a bottom-overflow bug in the tab bar: the bar had a hardcoded 64px
  height (`app_shell.dart`) that was smaller than its own content (icon +
  label + padding + margins), causing a `RenderFlex overflowed` error on
  most devices.
- Removed the fixed height so the bar sizes itself to its content inside a
  `SafeArea`, with tightened spacing so it can no longer overflow regardless
  of font scaling or device notch/home-indicator size.
- Redesigned the active-tab indicator: replaced the filled pill background
  with a subtle gold underline dot beneath the active tab, added a top
  drop-shadow for depth, and wrapped items in `Material`/`InkWell` for
  correct ripple feedback.

## Real Transfer, Top Up, Ledger, and More features

Previously, Transfer and Ledger were placeholder "Coming soon" screens, and
the dashboard's Quick Actions buttons (Transfer / Top up / Ledger / More)
did nothing. All four are now fully functional, backed by real local SQLite
persistence, following the existing Clean Architecture pattern (entity →
repository → use case → GetX controller → page).

### Data layer

- **`transactions` table** added via a DB migration (version bumped 1 → 2,
  `onUpgrade` implemented) — records every transfer leg and top-up with
  type, amount, note, and optional counterparty info.
- **`AccountRepository`** extended with atomic balance operations
  (`transferBetweenAccounts`, `debitAccount`, `creditAccount`), each backed
  by a single `db.transaction` to prevent partial updates, and each
  rejecting insufficient-funds cases with `InsufficientFundsException`.
- **`TransactionRepository`** (new) — records and lists transactions for a
  user, newest first.

### Domain layer

- **`Transaction`** entity + `TransactionType` enum (`transferOut`,
  `transferIn`, `externalTransfer`, `topUp`).
- **`TransferFunds`** use case — supports two modes:
  - `ownAccounts`: moves money between the user's own checking/savings,
    updating both balances and recording both ledger legs.
  - `toExternalRecipient`: debits the source account for a transfer to a
    named recipient/account number (no real destination exists locally, so
    this is a debit-only ledger entry, same as a real external wire).
- **`TopUpAccount`** use case — credits an account and records a `topUp`
  entry.
- **`GetTransactions`** use case — fetches a user's transaction history.
- **`ChangePassword`** use case — verifies the current password hash before
  updating it.

### Controllers

- **`AccountController`** gained `transferBetweenOwnAccounts`,
  `transferToExternalRecipient`, and `topUp`, each with `isSubmitting`
  loading state and automatic balance refresh after success.
- **`LedgerController`** (new) — loads and holds transaction history.
- **`AuthController`** gained `changePassword`.
- All new controllers registered in `InitialBinding`.

### Pages

- **Transfer** — real form with a mode toggle ("My Accounts" vs "Someone
  Else"), account picker chips showing live balances, amount/note fields
  with validation, inline error banner, and a success confirmation sheet.
- **Top Up** — target account picker, quick-amount chips ($25/$50/$100/$250)
  plus custom amount entry, note field, success confirmation.
- **Ledger** — real transaction list grouped by date (Today / Yesterday /
  date), credit entries in green, debit entries in red, per-type icons,
  pull-to-refresh, loading skeleton, and the original empty state preserved
  for new accounts with no history.
- **More** (new) — settings hub with working entries:
  - **Change password** — real form, updates the password hash in SQLite.
  - **Biometric login** — real toggle, persisted on-device via
    `flutter_secure_storage`.
  - **Manage devices** — session list with the current device flagged and
    a working "sign out" action per other session.
  - **Help center** — real FAQ accordion covering transfers, top-ups,
    ledger, and account security.
  - **Contact support** — real form that generates a ticket reference on
    submit.
  - **Terms & privacy** — full static terms content.
  - **Sign out** — moved here from being the only Profile-tab action;
    Profile still shows identity and its own sign-out button.
- **Dashboard Quick Actions** now do real things: Transfer and Ledger switch
  the bottom-nav tab; Top Up and More push their new pages.

### Notes

- Transfers to "Someone Else" only debit the sender, since the demo has a
  single local user and no counterparty account to credit — this mirrors
  how a real external wire would behave from the sender's ledger
  perspective.
