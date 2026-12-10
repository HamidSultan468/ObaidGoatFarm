# Testing & QA

Testing strategy and current, actual coverage — not aspirational. See [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) for the most up-to-date verified state.

## Strategy by layer

| Layer | Tooling | Approach |
|---|---|---|
| Backend unit tests | Vitest | Pure business logic (e.g. `Money` arithmetic) — no database or network required, fast, run on every change |
| Backend integration tests | Vitest + a real PostgreSQL instance | Auth flow, guards, audit logging against a real database — PostgreSQL is now available locally; automated integration suites are not written yet (live checks were done manually with curl — see IMPLEMENTATION_STATUS.md) |
| Backend type safety | `tsc --noEmit` | Whole-project type-check, run after any backend change |
| Flutter static analysis | `flutter analyze` | Lint + type-check, zero-tolerance (must be clean) |
| Flutter widget tests | `flutter_test` | Component/screen behavior with provider overrides for dependencies that touch platform channels (see `TokenStorage` abstraction, which exists specifically so `ApiClient` is testable without a real secure-storage plugin) |
| Flutter integration/E2E | `integration_test` package (not yet set up) | Full user flows against a running backend; so far done ad hoc instead — a disposable `puppeteer-core` script driving the real Flutter web build in headless Chrome against the real backend (see IMPLEMENTATION_STATUS.md's per-phase live UI runs) |
| Manual UI verification | Running the actual app | Per CLAUDE.md: UI changes are tested by actually running the feature in a browser/app, not just passing static checks |

## Current coverage (verified, as of the last IMPLEMENTATION_STATUS.md update)

- Backend: 104/104 unit tests passing (`Money` ×9, ledger balance ×6, tagged profitability ×5, gestation ×6, land area ×6, upload file-type ×7, encryption ×5, delivery timing ×5, backup cipher/format ×8, AI extraction ×10, WhatsApp ×7, report math/rounding ×12, idempotency ×10, env validation/CORS_ORIGIN ×3, JwtStrategy purpose-claim rejection ×3). Whole-project type-check clean. `npm audit --omit=dev`: 0 vulnerabilities.
- Flutter: 67/67 tests passing — adds notifications (6), backup (3), API error text (4), draft review card (3), AI/WhatsApp models (3), offline outbox controller (9), Reports screen (2; caught a real `DropdownButtonFormField` overflow on the report picker, fixed with `isExpanded` + ellipsis — see IMPLEMENTATION_STATUS.md "Bugs found and fixed during Phase 5"), Budgets/Recurring tabs (4; `budgets_recurring_test.dart`). `flutter analyze`: 0 issues.
- **Cross-phase completion pass (2026-11-05):** 23/23 live checks (`backend/scripts/e2e/completeness.e2e.mjs`) for Budgets, Recurring Templates (including run-now's balance posting and next-run-date advance, and that an inactive template refuses to run), full animal/land profile edits (`If-Match` conflict rejection on both), device-metadata-enriched sessions (and that a session with no device metadata degrades to `null` rather than erroring), bank reconciliation (toggle on/off, and that a line id from a different account is rejected), and the Admin Console's platform-wide system log (role-gated, filterable). Full regression of every other phase's E2E suite re-run clean: `farm` 40/40, `land-documents` 29/29, `reports-sync` 37/37, `security-qa` 60/60, `backup` 36/36, `ai-drafts` 27/27, `whatsapp` 28/28 (257/257; `notifications` unaffected, needs its separate SMTP helper). Live-verified in a real Chrome browser: Bank & Accounts' new tabs, Settings > Active sessions showing real device names, zero console/page errors.
- **Phase 6 / Phase 14 live security & QA sweep (2026-11-05):** 60/60 scripted checks (`backend/scripts/e2e/security-qa.e2e.mjs`), consolidated across every module at once rather than module-by-module: tenant isolation on every `:workspaceId`-scoped route (reads and writes, including that a blocked write genuinely never happened, and that a nonexistent sub-resource id still gets a uniform 403 rather than leaking existence), auth hardening (no/malformed/tampered tokens, password policy, duplicate email, refresh single-use rotation, logout revocation, rate limiting), full MFA lifecycle including the purpose-scoped challenge token, and input-validation probes (SQL-injection- and script-tag-shaped strings stored as inert literal text, oversized input rejected, unexpected fields rejected, negative amounts rejected). Found and fixed one critical issue (MFA bypass, DECISIONS.md D041) and one hardening gap (CORS fail-open default, D042) — see SECURITY.md "Phase 14 findings". Full regression of every earlier phase's E2E suite re-run clean afterward (219/224; the 5 not passing are `notifications.e2e.mjs` checks that need the separate `smtp-sink.mjs` helper running, not a regression).
- **Phase 6 accessibility pass (2026-11-05):** two icon-only buttons (`login_screen.dart`'s password-visibility toggle, `top_bar.dart`'s menu button) had no screen-reader label — fixed with localized tooltips (English + Urdu). WCAG contrast computed for every color pair in `AppColors`: found the dashboard KPI cards' label text (`Colors.white70`) failing AA contrast against all four accent colors — fixed to solid white (DECISIONS.md D040); one remaining partial gap and one open question (the shared border/divider color) documented rather than changed blindly, since fully closing them means adjusting the approved color palette.
- **Phase 5 live E2E (2026-11-04):** 37/37 scripted checks (`backend/scripts/e2e/reports-sync.e2e.mjs`) — per-role report access (8 reports for owner, 2 for staff, 403s for the rest), validation (unknown report/format, reversed range), financial-summary/balance-sheet/trial-balance exactness against the existing P&L/reports endpoints, CSV/Excel/PDF export correctness (independently cross-checked with Python `openpyxl` and `pymupdf` in a scratch venv — real spreadsheet and real PDF pages, not just a byte count), idempotency (retry-same-key replay, different-amount-same-key rejection, 5 concurrent submissions → 1 entry, per-user key scoping), `If-Match` conflict detection (stale edit refused 412, current edit kept) on both animals and land.
- **Phase 5 live UI (2026-11-04)**, Flutter web in a real Chrome instance (driven via the DevTools Protocol): logged in, opened Reports & Analytics, switched reports via the picker, changed the date range (live refetch confirmed by network log), the Financial Summary trend chart rendered with real data, CSV export confirmed end-to-end — server returned the exact byte count, Chrome's download manager received 100% of those bytes with the correct generated filename.
- **Phase 4 live E2E (2026-11-04):** notifications 31 (with a local SMTP server: `smtp-sink.mjs`), backup 36, AI + drafts 27, WhatsApp 28 (signed webhooks built like Meta's). Full regression with Phase 3 suites: 192/192.
- **Phase 3 live E2E (2026-11-04):** 70 scripted checks against the real API + PostgreSQL (40 Goat Farm, 30 Land + Documents), covering validation, lifecycle rules, profitability math, upload hardening, encryption on disk and cross-tenant isolation. Plus a Chrome UI pass driven through the DevTools protocol.
- **Live manual E2E (2026-11-04)** against a real PostgreSQL database: register, login, workspace seeding, income/expense posting, balances, P&L, trial balance, receipt verification, reversal + double-reversal rejection, unbalanced-entry rejection, tenant isolation (403); Flutter web login → dashboard → accounts in Chrome. Full table in IMPLEMENTATION_STATUS.md.
- The live E2E scripts are in `backend/scripts/e2e/` (`farm`, `land-documents`, `notifications` + `smtp-sink`, `backup`, `ai-drafts`, `whatsapp`, `reports-sync`, `security-qa`). `.github/workflows/ci.yml` now runs all but `notifications` against a real PostgreSQL service container — written but not yet exercised (needs a push/PR; see DEPLOYMENT.md).
- **Not yet covered**: live checks of the admin console's platform-level mutations (workspace/user activation, global role reassignment), budgets, recurring templates and approvals. MFA and sessions are now covered (see the Phase 6 sweep above).

## What "done" requires (per CLAUDE.md §5/§7)

A feature is not reported complete until the relevant tests above have actually been run and passed — not merely written. See [ACCEPTANCE_CRITERIA.md](ACCEPTANCE_CRITERIA.md) for the full Definition of Done.

## Security-specific testing (Phase 14) — done, see the sweep above

- ✅ Tenant isolation: verified a user cannot access another workspace's data, across every module, with a real outsider token (not a guessed/forged id — an actual second account).
- ✅ Auth: malformed/tampered/missing tokens rejected, refresh rotation single-use, logout revocation, rate limiting actually throttles, password policy enforced live.
- ✅ Financial integrity: already covered per-phase (unbalanced entries rejected, posted entries immutable, reversal exactness) — re-confirmed as part of the full regression re-run.
- File upload security: covered in the Phase 3 sweep (content-sniffed type, size limit, path sanitization). Backup/restore integrity: covered in the Phase 4 sweep (tamper/checksum/reference verification before any restore).
- Not performed: an independent third-party penetration test (needs an external firm — a Phase 15-adjacent, account-gated item, not something this pass could do itself).

## Known gaps

- CI pipeline is defined (`.github/workflows/ci.yml`) but not yet exercised — needs a push/PR and three repo secrets (see DEPLOYMENT.md).
- No test database/fixture strategy defined yet (needed once Phase 05+ introduces data-heavy flows).
- No load/performance testing yet.

## Language purity (Phase 2, 2026-12-03)

- `test/language_purity_test.dart` — English and Urdu ARB files define exactly the same keys; no Latin letters in any Urdu message (brand name excepted); no Urdu script in English messages; server-value labels (roles, accounts, weather, due dates, ages) in both languages.
- `test/notification_texts_test.dart` — every template key the backend defines is translated (reads `backend/src/modules/notifications/notification-templates.ts`); every template renders in Urdu with no English around user data; "Rs." with English digits; old English-sentence rows are recognised; admin announcements are left as written.
- Manual / browser sweep (Playwright + Chrome, 1400px and 390px, both languages): open every route and every dialog (open only, never submit), collect the accessibility text and flag Latin letters in Urdu mode / Urdu letters in English mode; what remains must be user data, the brand name or "Claude …" model names. Last run 2026-12-03: English 0 flagged; Urdu data-only.

## Customisation pack (2026-12-05, D070)

- `app/test/customization_test.dart` — font scale clamp / save / restore and the Fonts tab, menu order + hide rules (Dashboard and Settings never hidden) and persistence, accent colour persistence, branding overview parsing, picture shrinking and refusal of non-pictures.
- `app/test/dashboard_registry_test.dart` — one notifications panel, key-figures block present, ids unique.
- `backend/src/modules/branding/branding.service.spec.ts` — slot scoping, real-bytes type check, 1 MB limit, unknown slot, monogram rules; `dashboard-widgets.config.spec.ts`.
- Live API checks: PDF renamed to .png → 400, unknown slot → 400, script in monogram → 400, no token → 401.
- Browser (Chrome, 1400 and 390 px, English and Urdu): large text, logo + banner upload, monogram, accent, menu hide, Customize mode with a real drag of a block, notification tabs.

## Backup destinations (Feature 2, 2026-12-10)

- Backend (`backend/src/modules/backup/destinations/*.spec.ts`): AWS SigV4 against the published AWS test vector, `NetworkPolicy` (SSRF), provider registry, Google / Dropbox / OneDrive with mocked HTTP (token refresh, `invalid_grant`, chunked upload, folder creation), S3 and WebDAV with mocked HTTP, local folder on the real disk (path tricks refused), FTP against an in-process FTP server (including CRLF-injection and bounce refusal), SFTP with a fake `ssh2`, and the destination service with an in-memory Prisma fake (roles, secret redaction, internal keys not settable, failure isolation).
- Live API: `node backend/scripts/e2e/backup-destinations.e2e.mjs http://localhost:3000 ./storage` runs 33 checks against a running server (needs the dev test accounts the other E2E scripts also use).
- Flutter: `test/backup_storage_providers_test.dart` (provider layer, real temp directory) and `test/backup_destinations_section_test.dart` (empty, long text, Urdu, unavailable provider, S3 form validation and save + test, Google sign-in flow, test success and failure in English and Urdu, send / pause / disconnect with confirmation, browse, ADMIN sees no write actions, load failure) at 360 dp.
- Not covered by any test: real Google / Dropbox / Microsoft accounts, a real S3 / R2 bucket, a real NAS, FTPS against a real server, SMB, USB OTG / SD card on a physical phone (BACKUP_STORAGE.md section 7).

