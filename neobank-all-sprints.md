# CSE 499 Sprint Record – Sprint 1

This record is for:   ✗ W03 Sprint 1    ___ W04 Sprint 2    ___ W05 Sprint 3    ___ W06 Sprint 4

# Accountability Record

Each team member types of their name to affirm they completed the activity.

| Person | Completed Planning (by Tuesday) | Attended Standup |
| --- | --- | --- |
| Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro |
| Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu |
| Joy Oluwatofunmi | Joy Oluwatofunmi | Joy Oluwatofunmi |
| Nyasha Chimutapira | Nyasha Chimutapira | Nyasha Chimutapira |



# Sprint Planning

No later than Tuesday each team member records what features they will be working on for the sprint.

| Feature | Lead | Person Assigned | Task Description & Est. Hours |
| --- | --- | --- | --- |
| Flutter Project Setup | Ebenezer | Ebenezer | Create Flutter project, configure pubspec.yaml with sqflite and flutter_secure_storage packages (2 hrs) |
|  |  | Josaphat | Create GitHub repository, set up main/dev branches, push initial Flutter project (1 hrs) |
|  |  | Ebenezer | Set up SQLite local database: create tables for users and accounts (2 hrs) |
|  |  | Ebenezer | Build basic navigation shell with bottom navigation bar and placeholder screens (2 hrs) |
|  |  | Josaphat | Configure flutter_secure_storage for storing auth tokens securely on device (1 hrs) |
| User Registration Screen | Ebenezer | Ebenezer | Build Registration UI screen with name, email, password fields and Register button (2 hrs) |
|  |  | Ebenezer | Save new user data (name, email, hashed password) into SQLite users table (2 hrs) |
|  |  | Ebenezer | Add input validation: empty fields, invalid email format, duplicate email error messages (1 hrs) |
|  |  | Josaphat | Store auth token securely using flutter_secure_storage after successful registration (1 hrs) |
| User Login & Account Masking | Josaphat | Josaphat | Build Login UI screen with email, password fields and Login button (2 hrs) |
|  |  | Josaphat | Query SQLite users table to verify credentials on login; store session token securely (2 hrs) |
|  |  | Josaphat | Implement logout: clear session token from flutter_secure_storage, redirect to login (1 hrs) |
|  |  | Ebenezer | Build Account Masking utility: mask all but last 4 digits; add reveal toggle (2 hrs) |



# Standup

Record the results of your standup meeting.

| Person | Feature/Task | Progress Notes | Blockers/Help Needed |
| --- | --- | --- | --- |
| Ebenezer | Flutter Project Setup | Flutter project created. SQLite tables for users and accounts set up. Navigation shell done. | None |
| Josaphat | GitHub Repository | GitHub repo created with main/dev branches. Initial project pushed successfully. | None |
| Ebenezer | SQLite Setup | Users and accounts tables created and tested. Insert and query working correctly. | None |
| Ebenezer | User Registration UI | Registration screen built. Input validation working. Saving user to SQLite done. | None |
| Josaphat | User Login Screen | Login UI done. SQLite credential query working. Logout clears token correctly. | None |
| Josaphat | Account Masking | Masking utility built. Last-4-digits display done. Reveal toggle completed. | None |
| Joy | Navigation Shell | Navigation shell integrated. Placeholder screens for all main tabs working. | None |
| Nyasha | SQLite Schema Review | Reviewed SQLite table schema. Confirmed structure is correct for Sprint 2. | None |



# CSE 499 Sprint Record – Sprint 2

This record is for:   ___ W03 Sprint 1    ✗ W04 Sprint 2    ___ W05 Sprint 3    ___ W06 Sprint 4

# Accountability Record

Each team member types their name to affirm they completed the activity.

| Person | Completed Planning (by Tuesday) | Attended Standup |
| --- | --- | --- |
| Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro |
| Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu |
| Joy Oluwatofunmi | Joy Oluwatofunmi | Joy Oluwatofunmi |
| Nyasha Chimutapira | Nyasha Chimutapira | Nyasha Chimutapira |



# Sprint Planning

No later than Tuesday each team member records what features they will be working on for the sprint.

| Feature | Lead | Person Assigned | Task Description & Est. Hours |
| --- | --- | --- | --- |
| Account Dashboard | Josaphat | Josaphat | Build Account Dashboard UI: display checking balance, savings balance, and total net worth (3 hrs) |
|  |  | Josaphat | Query SQLite accounts table to load and display real balances on dashboard (2 hrs) |
|  |  | Ebenezer | Add quick-action shortcuts (buttons) on dashboard linking to Ledger and Transfer screens (2 hrs) |
|  |  | Ebenezer | Seed SQLite with mock account data for testing dashboard display (1 hrs) |
| Transaction Ledger | Ebenezer | Ebenezer | Build Transaction Ledger UI: scrollable list showing date, amount, vendor, direction (in/out) (3 hrs) |
|  |  | Ebenezer | Create SQLite transactions table and seed with mock transaction data (2 hrs) |
|  |  | Josaphat | Implement keyword search bar that filters displayed transactions in real time (2 hrs) |
|  |  | Joy | Add pull-to-refresh functionality on the transaction list (1 hrs) |
| SQLite Data Layer | Nyasha | Nyasha | Create DatabaseHelper class to manage all SQLite operations (open, close, CRUD) (3 hrs) |
|  |  | Nyasha | Write insert, update, delete, and query methods for users, accounts, and transactions tables (3 hrs) |
|  |  | Joy | Write unit tests for all DatabaseHelper methods (2 hrs) |



# Standup

Record the results of your standup meeting.

| Person | Feature/Task | Progress Notes | Blockers/Help Needed |
| --- | --- | --- | --- |
| Josaphat | Account Dashboard UI | Dashboard screen built. Balance cards displaying correctly from SQLite mock data. | None |
| Ebenezer | Quick-Action Shortcuts | Shortcut buttons added to dashboard. Navigation to Ledger and Transfer screens working. | None |
| Ebenezer | Transaction Ledger UI | Ledger screen built. Scrollable transaction list loading from SQLite. | None |
| Josaphat | Transaction Search | Search bar implemented. Real-time filtering working on transaction list. | None |
| Nyasha | DatabaseHelper Class | DatabaseHelper created. All CRUD methods for users, accounts, transactions working. | None |
| Joy | Pull-to-Refresh | Pull-to-refresh added to transaction ledger. Reloads data from SQLite correctly. | None |
| Joy | Unit Tests | Unit tests written for all DatabaseHelper methods. All tests passing. | None |
| Nyasha | Mock Data Seeding | Mock accounts and transactions seeded into SQLite for testing all screens. | None |



# CSE 499 Sprint Record – Sprint 3

This record is for:   ___ W03 Sprint 1    ___ W04 Sprint 2    ✗ W05 Sprint 3    ___ W06 Sprint 4

# Accountability Record

Each team member types their name to affirm they completed the activity.

| Person | Completed Planning (by Tuesday) | Attended Standup |
| --- | --- | --- |
| Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro |
| Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu |
| Joy Oluwatofunmi | Joy Oluwatofunmi | Joy Oluwatofunmi |
| Nyasha Chimutapira | Nyasha Chimutapira | Nyasha Chimutapira |



# Sprint Planning

No later than Tuesday each team member records what features they will be working on for the sprint.

| Feature | Lead | Person Assigned | Task Description & Est. Hours |
| --- | --- | --- | --- |
| P2P Transfer Screen | Joy | Joy | Build P2P Transfer UI: recipient email/phone field, amount field, and Send button (3 hrs) |
|  |  | Joy | Validate recipient exists in SQLite users table before allowing transfer (2 hrs) |
|  |  | Josaphat | Deduct amount from sender account and credit recipient account in SQLite (2 hrs) |
|  |  | Josaphat | Record completed transfer as a transaction entry in SQLite transactions table (2 hrs) |
| Transfer History Integration | Ebenezer | Ebenezer | Ensure P2P transfers appear in Transaction Ledger with correct label and direction (2 hrs) |
|  |  | Ebenezer | Add transfer category tag to transactions so they are searchable in ledger (1 hrs) |
|  |  | Nyasha | Test full P2P flow: send funds, verify balance update, verify ledger entry (2 hrs) |
| UI Polish & Accessibility | Nyasha | Nyasha | Apply consistent color theme and typography across all screens (2 hrs) |
|  |  | Nyasha | Add loading indicators on all screens that read from SQLite (1 hrs) |
|  |  | Joy | Ensure all text fields have proper labels and error messages for accessibility (2 hrs) |
|  |  | Ebenezer | Fix any navigation bugs identified during Sprint 2 review (1 hrs) |



# Standup

Record the results of your standup meeting.

| Person | Feature/Task | Progress Notes | Blockers/Help Needed |
| --- | --- | --- | --- |
| Joy | P2P Transfer UI | Transfer screen built. Recipient validation against SQLite users table working. | None |
| Josaphat | Balance Update Logic | Sender balance deducted and recipient balance credited correctly in SQLite. | None |
| Josaphat | Transfer Transaction Entry | Completed transfers recorded in SQLite transactions table with correct data. | None |
| Ebenezer | Ledger Integration | P2P transfers now appear in Transaction Ledger with correct labels and direction. | None |
| Ebenezer | Transfer Category Tag | Category tag added. Transfers searchable by keyword in ledger. | None |
| Nyasha | UI Theme | Consistent color theme and typography applied across all screens. | None |
| Nyasha | P2P Flow Testing | Full P2P flow tested: send, balance update, and ledger entry all working correctly. | None |
| Joy | Accessibility | Labels and error messages added to all text fields. Loading indicators added. | None |



# CSE 499 Sprint Record – Sprint 4

This record is for:   ___ W03 Sprint 1    ___ W04 Sprint 2    ___ W05 Sprint 3    ✗ W06 Sprint 4

# Accountability Record

Each team member types their name to affirm they completed the activity.

| Person | Completed Planning (by Tuesday) | Attended Standup |
| --- | --- | --- |
| Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro | Opong Ebenezer Jules Samu Tro |
| Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu | Mukendji Josaphat Ngandu |
| Joy Oluwatofunmi | Joy Oluwatofunmi | Joy Oluwatofunmi |
| Nyasha Chimutapira | Nyasha Chimutapira | Nyasha Chimutapira |



# Sprint Planning

No later than Tuesday each team member records what features they will be working on for the sprint.

| Feature | Lead | Person Assigned | Task Description & Est. Hours |
| --- | --- | --- | --- |
| End-to-End Testing | Nyasha | Nyasha | Test full user flow: Register → Login → Dashboard → Ledger → Transfer → Logout (3 hrs) |
|  |  | Nyasha | Test Account Masking: verify numbers masked by default and reveal toggle works (1 hrs) |
|  |  | Joy | Test edge cases: wrong password, duplicate email, invalid transfer recipient (2 hrs) |
|  |  | Ebenezer | Fix all bugs identified during end-to-end testing (3 hrs) |
| Final UI Polish | Joy | Joy | Final review of all screens for visual consistency and spacing (2 hrs) |
|  |  | Josaphat | Verify all error messages are clear and user-friendly (1 hrs) |
|  |  | Nyasha | Test app on multiple screen sizes (phone and tablet emulators) (2 hrs) |
| Project Submission & Demo Video | Ebenezer | Ebenezer | Complete project submission worksheet with all required information (2 hrs) |
|  |  | Ebenezer | Record demonstration video showing all core features and code walkthrough (3 hrs) |
|  |  | Josaphat | Each team member records their portion of the demo video (2 hrs) |
|  |  | Nyasha | Push final code to GitHub. Ensure all commits are on main branch. (1 hrs) |



# Standup

Record the results of your standup meeting.

| Person | Feature/Task | Progress Notes | Blockers/Help Needed |
| --- | --- | --- | --- |
| Nyasha | End-to-End Testing | Full user flow tested successfully. All core requirements working end-to-end. | None |
| Joy | Edge Case Testing | Wrong password, duplicate email, and invalid transfer all handled correctly. | None |
| Ebenezer | Bug Fixes | All bugs from testing fixed and verified. App stable on emulator. | None |
| Joy | Final UI Polish | All screens reviewed. Visual consistency confirmed across the app. | None |
| Josaphat | Error Messages | All error messages reviewed and updated to be clear and user-friendly. | None |
| Nyasha | Multi-Screen Testing | App tested on phone and tablet emulators. Layout responsive on all sizes. | None |
| Ebenezer | Submission Worksheet | Project submission worksheet completed with all required information. | None |
| Ebenezer | Demo Video | Demonstration video recorded showing all features and code walkthrough. | None |
| Josaphat | Final GitHub Push | All final code pushed to main branch. Repository clean and ready for review. | None |

