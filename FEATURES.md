# Features

Feature inventory by module, with build status. This is the practical, user-facing companion to [REQUIREMENTS.md](REQUIREMENTS.md) (which states requirements) and [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) (which tracks verification). Status tags: ✅ built & working · 🟡 partial · ⬜ planned, not built.

## Authentication & Account
- ✅ Register with email + password
- ✅ Log in / log out
- ✅ Session persists across app restarts (secure token storage + auto-refresh)
- ✅ Multi-factor authentication (TOTP) — enroll (QR + manual secret), confirm, disable-with-proof, step-up login challenge
- ✅ Device/session management — view active sessions (with a friendly device name/platform reported at login, DECISIONS.md D045), revoke one
- ✅ Forgot/reset password — a 6-digit one-time code (self-service request + a Super Admin "generate code" fallback for when SMTP isn't configured); `/forgot-password` screen — 2026-12-02, DECISIONS.md D062
- ✅ Change email / change password from Settings — both require the current password as proof — 2026-12-02, DECISIONS.md D062

## Workspaces (multi-tenant)
- ✅ Create a workspace — backend + real Flutter screen (`CreateWorkspaceScreen`), shown automatically to an authenticated user with none
- ✅ Invite a member to a workspace — backend + a real "Invite member" Quick Action on the dashboard (email + role), also available from the Staff tab
- ✅ List workspaces — a real workspace switcher in the top bar (`WorkspaceSwitcher`)
- ✅ Per-workspace role management — `WorkspaceRole` enforced server-side via `WorkspaceGuard` + `RolesGuard`
- ✅ Staff tab — every active member with role/joined/last-active; OWNER/ADMIN can change a member's role or remove them (soft-deactivated, never hard-deleted) — DECISIONS.md D048
- ✅ Six workspace roles: Owner, Admin, Manager, Accountant (view-only financial reports + tasks, 2026-11-06), Staff, Viewer
- ✅ Staff Task Assignment — assign/edit/delete/reassign a task (title, priority, due date+time, related-area tag, description) to any member; the assignee moves it forward Pending → In Progress → Done; instant in-app notification on assign/complete, and an automatic "overdue" warning to owners/admins (same engine as health/kidding/lease reminders) — Staff tab's new "Tasks" sub-tab (filter/search/table) and a dashboard "Staff Notifications" card (overdue/due-today dot, click for detail) — DECISIONS.md D054

## Super Admin Console (platform-level, separate from workspaces)
- ✅ View all workspaces / all users platform-wide
- ✅ Activate/deactivate a workspace or user — Super Admin Owner + MFA required
- ✅ Reassign a user's platform role (ADMIN ↔ USER) — Super Admin Owner + MFA required
- ✅ System Logs — every `AuditLog` row platform-wide (not scoped to one workspace), with an action filter
- ✅ Feature flags — simple per-workspace module on/off switches (Crops, Inventory, Milk Records, Household Accounts, AI Assistant, Weather), genuinely wired into the sidebar, router, and (Weather, since 2026-12-02) the dashboard widget grid itself, not just cosmetic — 2026-12-02, DECISIONS.md D062, D063
- ⬜ Client licensing, API/provider settings, theme management — see [ADMIN_CONSOLE.md](ADMIN_CONSOLE.md)

## Dashboard
- ✅ Hero banner + KPI row — gradient banner with workspace name/tagline, then Total Goats / Crops Growing always, Total Income / Total Expenses for roles that may view financial reports (2026-11-07 redesign — DECISIONS.md D058)
- ✅ Sidebar navigation — Dashboard, Goat Farm, Crops, Land, Inventory, Milk Records, Household Accounts, My Records, Staff, Reports & Analytics, Customers & Suppliers, Bank & Accounts, Invoices, AI Assistant, Settings, Notifications, Help & Support, About (as of 2026-12-02, DECISIONS.md D059–D062); Crops/Inventory/Milk Records/Household Accounts/AI Assistant each individually hideable per-workspace via Feature Flags (D062)
- ✅ Global search — real results from sidebar + hidden-from-menu destinations + the caller's workspaces
- ✅ Drag-and-drop customization — long-press to enter Edit Mode, drag to reorder across a 2-column desktop / 1-column mobile grid, resize, hide/show, OWNER-settable workspace default, role-filtered even after Reset (built 2026-11-06, removed the next day per UI/UX feedback — D057 — then rebuilt and expanded 2026-11-07 to include the 4 new widgets below — DECISIONS.md D058)
- ✅ Quick Actions tile grid — New Income, New Expense, Scan Receipt, Reports, Invite Member, Backup Now, all real
- ✅ Recent Transactions feed — real, from the accounting engine, shown as a Date/Description/Amount table
- ✅ Financial Report — real `financial-summary` data, premium animated chart (gradient fill, curved lines, interactive tooltips) plus a "Tips" strip of insights computed from the same real data — never fabricated (DECISIONS.md D053)
- ✅ Top Expenses widget — donut chart built from the same real P&L data as the Financial Report (2026-11-07 — DECISIONS.md D058)
- ✅ Notifications panel — real unread notifications inline on the dashboard
- ✅ Goat Farm widget — real herd counts + next due health/kidding tasks
- ✅ Agriculture widget — crops currently growing, real (2026-11-07 — DECISIONS.md D058)
- ✅ Milk Record widget — average/day and 30-day total from real dairy logs (2026-11-07 — DECISIONS.md D058)
- ✅ Low Stock (Inventory) widget — items at or below their threshold, links to the Inventory screen (2026-11-07 — DECISIONS.md D058)
- ✅ Weather widget — live current conditions + 4-day forecast via Open-Meteo (free, no key); OWNER/ADMIN can set the workspace's location inline (2026-11-07 — DECISIONS.md D058); genuinely hidden from the dashboard when the Weather feature flag is off, confirmed live (2026-12-02, DECISIONS.md D063)
- ✅ Customers & Suppliers Notifications widget — new customer/supplier added, customer payment received, delivery late (DECISIONS.md D055)
- ✅ Top 3 Businesses widget — admin-curated tips (Goat Farm/Dairy Farm/Agriculture), image + title + short tip + "Read More" (DECISIONS.md D055)

## Dairy, Crops & Inventory (2026-11-07 — DECISIONS.md D058)
- ✅ Milk Records — per-animal dairy log (date, quantity in liters), summary (total + average/day) over a configurable window, RECORD_MANAGERS-gated delete; dedicated `/milk-records` screen (list + per-animal filter + add + delete) added to the main sidebar menu (2026-12-02 — DECISIONS.md D060; previously the backend/dashboard widget existed with no way to actually add a record from the UI)
- ✅ Crops — optionally tied to a land parcel, status lifecycle (Planted → Growing → Harvested/Failed), yield recorded on harvest, "currently growing" summary, RECORD_MANAGERS-gated delete; dedicated `/crops` screen (list + status filter + add + mark harvested) added to the main sidebar menu (2026-11-07 — DECISIONS.md D059)
- ✅ Inventory — feed/medicine/supply items with quantity + low-stock threshold, dedicated Inventory screen with restock and low-stock warning, RECORD_WRITERS-gated create
- ✅ Weather — real, live forecast only (no fabricated data); 404 until a location is set

## Branding / Workspace
- ✅ Workspace rename — `PATCH /workspaces/:id`, OWNER/ADMIN only, audited; the top bar's workspace selector is now always visible (even with a single workspace) with a "Rename workspace" action (DECISIONS.md D053)

## Financial Management (Phase 05)
- ✅ Chart of accounts — default accounts seeded per workspace, custom accounts, balance + statement views, deactivate (not delete)
- ✅ Record income / expense / transfer — guided forms that post a correct double-entry transaction without the user handling debits/credits directly
- ✅ Customer & supplier contacts, with a per-contact ledger (every entry tagged to them); a real contact detail page (`/contacts/:id`) with delivery tracking (order date, expected delivery date, Pending/Delivered, "Late" shown once the expected date passes) — DECISIONS.md D055
- ✅ Reports — Profit & Loss (now powers the real dashboard KPIs), trial balance, simplified cash flow, liquid (bank) balance
- ✅ Budgets — set an amount per account/period, check progress against actual activity, now with a Flutter screen (progress bar, red past 100%)
- ✅ Recurring transaction templates — manual "run now" trigger (no unattended scheduler yet), now with a Flutter screen (active toggle + run now)
- ✅ Bank reconciliation — flag a posted line as matched against a real bank statement, from the Account Statement sheet
- ✅ Approval workflow — entries above a workspace-set threshold require OWNER/ADMIN approval before posting
- ✅ Reversal — the only way to correct a posted entry; posted entries are otherwise immutable
- ✅ QR-verified receipts — a public, minimal-disclosure verification endpoint for a receipt's authenticity
- ✅ Household Accounts — personal/family money, kept in its own book (`Account.isHousehold`/`JournalEntry.isHousehold`) but posted through the same double-entry ledger as the farm's business books, never a parallel system; own chart of accounts (Cash/Bank + income/expense categories, lazily seeded), dedicated `/household` screen (record income/expense, reverse, summary), OWNER/ADMIN only — 2026-12-02, DECISIONS.md D061
- ✅ Invoices as a first-class document — itemized, issue/mark-paid lifecycle, each posting a real ledger entry (never a parallel system), PDF download, dedicated `/invoices` screen — 2026-12-02, DECISIONS.md D062
- See [ACCOUNTING.md](ACCOUNTING.md) for the full module overview and known simplifications

## Goat Farm Management (Phase 06)
- ✅ Animal profiles with pedigree, offspring, ownership, dietary notes; sold/deceased lifecycle
- ✅ Profile photo — tap the avatar on the animal detail screen or herd list to upload/change it; reuses the existing encrypted Attachment pipeline (DECISIONS.md D047)
- ✅ Health & vet records with next-due dates; weight history
- ✅ Breeding: mating → pregnancy → kidding (kids registered automatically); 150-day expected kidding
- ✅ Farm schedule (due/overdue health tasks, expected kiddings) on the Goat Farm screen and dashboard
- ✅ Per-animal income/expense/net from tagged transactions
- ✅ Edit a full animal profile from the UI (tag, name, breed, dates, pedigree, ownership, diet, notes) — not just health status
- ✅ Feed inventory — a real category within the existing Inventory module (not a parallel system), with a category filter and quick-pick presets; low-stock alerting already applies to it generically — 2026-12-02, DECISIONS.md D062
- ✅ Health record templates — 4 ready presets (CDT Vaccination, Deworming, Routine Checkup, Hoof Trimming) that fill type/description/medicine/next-due, still fully editable — 2026-12-02, DECISIONS.md D062
- ⬜ Push reminders (beyond the existing in-app/email ones), WhatsApp entry — see [GOAT_FARM.md](GOAT_FARM.md)

## Land Management (Phase 07)
- ✅ Parcels with khasra number, tenure, leases, owner, land use, status
- ✅ Kanal / marla / acre / sq ft / sq m / hectare conversions (marla = 272.25 sq ft)
- ✅ Per-parcel profitability and an all-land report
- ✅ Edit a full parcel from the UI (name, area, location, tenure, lease terms, notes) — not just status
- ✅ Map pin per parcel — free OpenStreetMap tiles (no API key), tap-to-drop-pin or type latitude/longitude directly, shown live on the parcel detail screen — 2026-12-02, DECISIONS.md D063
- ⬜ Purchase/sale/lease templates — see [LAND_MANAGEMENT.md](LAND_MANAGEMENT.md)

## Documents & Records (Phase 08)
- ✅ Encrypted photo/PDF attachments on animals, land, transactions, contacts, or general
- ✅ My Records library with module filter and search
- ✅ OCR (free, on-device via Google ML Kit — Android/iOS): photo → recognized text → editable → saved and searchable; on platforms with no on-device engine (Web/Windows desktop) the same dialog honestly says so and takes typed text instead, never a fake result — 2026-12-02, DECISIONS.md D063
- ✅ Voice notes (free, on-device/browser speech-to-text, no paid API): speak → transcript → saved as a small searchable text document, in My Records and on any record's attachments card — 2026-12-02, DECISIONS.md D063
- ⬜ Universal "Add new" top-bar menu — removed from the top bar (2026-11-06 dashboard redesign, DECISIONS.md D053); each module keeps its own "Add"/"Record"/"Invite" entry points
- ⬜ Export templates — see [DOCUMENTS_MEDIA.md](DOCUMENTS_MEDIA.md)

## Notifications (Phase 09)
- ✅ Bell with unread badge, preview panel, Notifications screen
- ✅ Automatic reminders (animal health, kidding, lease end, approvals) with owner-chosen recipients
- ✅ Manual messages (owner/admin) and platform announcements (Super Admin Owner)
- ✅ Per-user in-app/email choices and quiet hours; email via SMTP with retries
- ✅ Local push notifications (free, on-device/browser — no Firebase/APNs account needed): vaccine/breeding due-date and low-stock reminders from real data, plus a user-set daily feeding reminder; Settings on/off toggle and a test-notification button — refreshed once per app session, so freshness depends on how often the app is opened (documented in-app, not hidden) — 2026-12-02, DECISIONS.md D063
- ⬜ Server-pushed notifications (Firebase/APNs) for a closed app/tab — see [NOTIFICATIONS.md](NOTIFICATIONS.md)

## Backup (Phase 10)
- ✅ Encrypted manual and daily backups, verify, download, delete, dashboard card
- ✅ Restore into a new workspace (from a stored backup or a downloaded file); workspace switcher
- ✅ Manual Cloud Backup — one-tap "Download / share latest backup" plus a Share action on every backup, opening the OS share sheet (Drive, WhatsApp, email…) or falling back to a plain download where no share target exists (e.g. Web) — 2026-12-02, DECISIONS.md D063
- 🟡 **Backup destinations (Feature 2, 2026-12-10, DECISIONS.md D084)** — extra encrypted copies after every backup, per workspace, owner-managed. Built and unit / live-API tested; the cloud sign-ins have **not** been run against real Google / Dropbox / Microsoft accounts (they need the owner's developer apps), see [BACKUP_STORAGE.md](BACKUP_STORAGE.md):
  - ✅ Google Drive (OAuth, `drive.file`, folder "CHAWLI SMART FARMS Backups"), Dropbox, OneDrive (Microsoft Graph), Amazon S3 / Cloudflare R2 / any S3-compatible
  - ✅ NAS and network: WebDAV, FTP / FTPS, SFTP (needs `npm install ssh2`), Windows share (SMB, Windows server only)
  - ✅ Offline: a folder on the server, a folder on the phone or PC (SD card, USB OTG, Windows folder), or the system "save to" picker
  - ✅ Connection test with a plain result, "Send latest backup here", browse and restore from a destination (always into a NEW workspace), pause, disconnect, per-destination status, "Copied to 2 of 3 places"
  - ✅ English and Urdu, right-to-left, 360 dp

## AI & WhatsApp (Phase 11)
- ✅ AI Assistant: text (English/Urdu/Roman Urdu) or receipt → draft → review → approve
- ✅ AI keys per workspace (encrypted), failover, monthly limits, usage
- ✅ WhatsApp: link your phone, send a message, get a draft to approve
- ✅ Voice-to-record: a mic button on the AI Assistant's text field (free, on-device/browser speech-to-text) fills the same field a typed message would — still goes through the same draft/review/approve pipeline, never an unreviewed write — 2026-12-02, DECISIONS.md D063
- ⬜ Live WhatsApp use needs your own WhatsApp Business number — see [WHATSAPP_INTEGRATION.md](WHATSAPP_INTEGRATION.md)

## WhatsApp control, connection check & Scanner (2026-12-09)
- WhatsApp screen: connection check (Connected / Partly working / Not connected / Checking, each check with its reason, Test connection) and a voice-or-text command panel showing what was heard, how it was understood and what happened.
- WhatsApp questions answered read-only (feed, bank transactions, balance, herd, milk, expenses, income, tasks); records become approval-only drafts; delete/reverse/send-money refused. Voice notes via an optional speech-to-text key; photos filed by caption into goat / land / general folders. See WHATSAPP_INTEGRATION.md.
- Scanner (from Tangent Smart Scanner): ML Kit document scanner on Android (edge detection, perspective correction, multi-page), camera fallback elsewhere, on-device text reading, save to General / a goat / a land parcel's documents, QR/barcode reading. Drawer → Scanner, or say "scan karo".

## Reporting & Analytics (Phase 12)
- ✅ 8 cross-module reports: financial summary (with a monthly income/expense/net trend chart), balance sheet, trial balance, farm performance, animal growth (ADG), land income & expenses, audit log, operations — one generic report model/renderer covers all of them, so a new report needs no new UI
- ✅ Role-gated per report (finance/farm/audit viewers) — the report picker only ever offers what the signed-in member may open, server-enforced
- ✅ CSV / Excel (hand-written OOXML, no vulnerable dependency) / PDF export, identical figures to the on-screen table, downloaded through the browser's save dialog
- ✅ Date-range, "as of," or no date filter depending on the report; exports always match what's on screen
- ✅ Saved reports — name + report type + params, re-runs the real report (never a stored snapshot) — 2026-12-02, DECISIONS.md D062
- ⬜ Scheduled reports (needs a background job system), a dedicated chart per report beyond the financial summary's trend — see [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md)

## Offline Mode (Phase 13)
- ✅ Write-outbox for income/expense/transfer/animal weight/health: queued encrypted when offline, auto-retried on reconnect with the same idempotency key (never double-posts), manual retry/discard from a sync-status panel
- ✅ Optimistic concurrency (`If-Match`/412) on animal and land parcel edits — a stale edit is refused, never silently overwritten
- 🟡 Deliberately a write queue, not an offline read cache — see [OFFLINE_SYNC.md](OFFLINE_SYNC.md) for scope

## Account tiers, vertical Settings & Back navigation (2026-12-09 — DECISIONS.md D072)
- ✅ Four account tiers derived from the server's roles: Super Admin, Admin, Managerial Staff, Client (see [ROLES_PERMISSIONS.md](ROLES_PERMISSIONS.md)). Shown in the top bar ("Tier · role"), the account card, the Home header dialog and the Admin Panel. The test/preview login still works and lands as Admin.
- ✅ Admin Panel (`/admin-panel`, Admin and Super Admin): your access, the four tiers with member counts, people grouped by tier, invite (managers only), and a read-only Platform overview for platform ADMIN accounts.
- ✅ Super Admin Panel (`/admin`, Super Admin only): Workspaces, Users (incl. platform role ADMIN/USER) and System Logs as vertical section pages; feature flags unchanged.
- ✅ Settings is one vertical list of cards (no tabs, no horizontal strips): Account, Languages, When the app opens, Themes, Day/Night, Designs, Fonts, Dashboard, Rearrange tabs by touch, Menu, Logo & pictures, Notifications, Workspace, Security, Admin Panel, Super Admin Panel. Each opens its own page (`/settings/<id>`); panels only appear for the tiers allowed to open them.
- ✅ Back: Android system back, Alt+Left and the mouse back button return to the previous page of the in-app history (falling back to the parent page); the drawer closes first; on Home, back leaves the app.
- ✅ Back / Forward buttons (2026-12-09 — DECISIONS.md D073): 3D leather + gold buttons wired to the same history — on phones a strip above the bottom navigation (every page, Home included), on desktop at the start of the top bar; a direction without a page is dimmed and disabled in place; mirrored in Urdu; Alt+Right and the mouse forward button go forward.
- ✅ Touch to move tabs: a switch (off by default) enables long-press drag of the bottom-bar tabs and the Home tiles; the bottom-tab order can also be dragged in Settings and reset.
- ✅ Dashboard customization: per Home tile size Small/Medium/Large, drag to reorder, accent colour (4), tile lettering (reference / Poppins / Playfair Display) and size (85–130%); saved on the device; Reset dashboard.
- ✅ English is the base language: every fresh start opens in English on Home ("Start in English" on by default), with no module preselected (Goat Farm is not highlighted).

## Missing-features pack (2026-12-10 — DECISIONS.md D074–D082)
- ✅ Feed log: per goat or group, filters by date and goat, total per day / week (Goat Farm and Inventory)
- ✅ Land templates: Buy / Sell / Lease with a balanced ledger entry, payment split, documents
- ✅ Recurring income / expense posts itself on its due date (daily worker + app start); Auto / Manual marks; Run now still works
- ✅ Scheduled reports (daily / weekly / monthly, time, format) with the files in Saved Reports, and a chart for every report
- ✅ Export templates: columns, date range and format saved; one tap exports
- ✅ Offline read of the main lists with a banner and automatic refresh
- ✅ Per-member feature permissions with a "No permission" page and server enforcement
- ✅ Server error messages and validation reasons in Urdu (catalog with a completeness test)
- 🟡 Super Admin: client licences, API / provider settings, theme for all clients (built and tested; not yet seen on a device, needs a Super Admin account with MFA)
- ⬜ Push notifications with the app closed (needs the owner's Firebase project)
- ⬜ Google Drive / Dropbox / OneDrive: the code is built; going live needs the owner's developer apps and `.env` values (steps in [BACKUP_STORAGE.md](BACKUP_STORAGE.md) section 6)

## Appearance
- ✅ Theme switcher in Settings — "Modern Blue" (original, default), "Professional" (charcoal sidebar, emerald/gold accents, sharper corners), and "Luxury Black & Gold" (pure black/warm-cream surfaces, gold hairline-bordered KPI cards, a bundled-offline serif display heading, a confidentiality footer) — 2026-12-02, DECISIONS.md D064. Picking one repaints the sidebar, KPI cards, and dashboard/report charts immediately (DECISIONS.md D050). Persisted to this browser profile (2026-11-07 — DECISIONS.md D059), like the language switcher below — a different browser profile (e.g. a separate Incognito window) still starts from the default, since that storage is never shared across profiles.
- ✅ Day/Night override — "Auto" (follows the device's own light/dark setting, as before), or pin to Day/Night regardless of the device setting, for every theme — 2026-12-02, DECISIONS.md D064.

## Localization
- ✅ English/Urdu language switcher in Settings, plus a compact EN/اردو toggle in the top bar reachable from any screen (2026-11-07 — DECISIONS.md D059) — both genuinely change the running app's locale, not just a translated-but-inert control; persisted to this browser profile
- ✅ Pure English / Urdu on every screen, dialog, menu, toast and server notification (2026-12-03 — DECISIONS.md D066): one ARB system, no mixed text, "Rs." and English digits in both languages, notifications translated from a structured template, errors described in the active language. User data (names, tags, memos) is never translated.
- ✅ Completion pass (2026-12-03 — DECISIONS.md D067): Urdu PDF / CSV / Excel / invoice exports, language pill on phones, real data search in the top bar, bell opens Notifications, safe contact / animal delete, server-down spinner with automatic retry.
- ✅ Customisation pack (2026-12-05 — DECISIONS.md D070): Settings tabs incl. Fonts (text size), Logo & pictures (+ monogram, no code), Menu order / hide, accent colour; one tabbed notifications panel; movable dashboard blocks incl. headline figures and quick-action tiles; redesigned dashboard header, KPI cards and empty chart.
- ✅ Core screens translated: login (including the MFA challenge step), sidebar navigation, dashboard title, settings section headers, workspace creation
- ✅ RTL verified by an automated test (`app/test/l10n_test.dart`) — Urdu renders with `TextDirection.rtl`
- 🟡 Deeper copy still English-only: dialog bodies (MFA/Admin screens), backend-sourced error messages, module-placeholder subtext — see DECISIONS.md D014 for the exact boundary

## Hidden screens and Home on real data (2026-12-10 — DECISIONS.md D083)
- ✅ Old Dashboard, Milk Records and Saved Reports are in the side menu (the new Home stays Home)
- ✅ Milk Records: add, edit and delete (edit is new)
- ✅ Home Notifications: real unread notifications and real low stock; "No new notifications" when there are none
- ✅ Home Bank Management: real bank accounts, balances, one total and the last 4 digits (set by the owner or an admin)
- ✅ Home Weather: live for the workspace location, on/off switch (per device), clear states for no location / offline
- ✅ Home Tips: the newest saved tip from Settings, updated at once
- ✅ Home banner, Goat Farm and Agriculture pictures from Settings, Logo & pictures
- ✅ WhatsApp Business number saved with an honest connection status
- 🟡 Leave requests and server-side low-stock notifications do not exist in the app (nothing to show on Home); low stock comes from the inventory list
