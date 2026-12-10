# Architectural Decisions

This log records significant technical decisions for the Tangent Smart Manager platform, in chronological order. Each entry captures the decision, the reasoning, and known trade-offs. Do not delete past entries; append superseding decisions instead.

---

## 2026-11-03 — D001: Client stack — Flutter

**Decision:** Build all client applications (Android, iOS, Web, Windows) from a single Flutter/Dart codebase.

**Reasoning:**
- Single codebase compiles natively to all four required targets plus macOS/Linux at no extra cost.
- Strong fit for a data-dense, consistent financial UI across platforms (one widget tree, one design system).
- Mature offline-first story (local persistence + sync) needed for Phase 13 (Offline Mode & Synchronization).
- Chosen by the project owner over React/Next.js+Capacitor+Electron and React Native+Expo alternatives.

**Trade-offs accepted:**
- iOS builds/signing require a macOS machine (Xcode) — cannot be produced or verified from this Windows development machine. CI/CD or a Mac build host will be required before an iOS release.
- Flutter SDK was not present on the development machine as of this decision; see D002.

**Status:** Confirmed by project owner.

---

## 2026-11-03 — D002: Backend stack — NestJS (Node.js/TypeScript)

**Decision:** Backend API built on NestJS (TypeScript), using Prisma as the ORM against PostgreSQL.

**Reasoning:**
- NestJS gives a modular, testable architecture (modules/providers/guards) that maps cleanly onto the platform's many domains (accounting, goat farm, land, notifications, AI, etc.) required by CLAUDE.md §2 ("modular architecture and reusable components").
- Strong built-in support for DI, guards (RBAC), interceptors (audit logging), pipes (validation) — all required by CLAUDE.md §3/§4/§7.
- Prisma's `Decimal` type maps to PostgreSQL `numeric`, giving exact decimal arithmetic for money — never floating point, per CLAUDE.md §3.
- TypeScript end-to-end (shared DTO/type conventions) if a web client is ever added alongside Flutter.

**Trade-offs accepted:**
- Node/npm were present on the dev machine; PostgreSQL and Docker were not — see D003.

**Status:** Confirmed by project owner.

---

## 2026-11-03 — D003: Local development database provisioning

**Context:** Neither PostgreSQL nor Docker is installed on the current development machine. This blocks running real migrations and integration tests against Postgres until resolved.

**Status:** OPEN — pending project owner input. See IMPLEMENTATION_STATUS.md for the current workaround and open questions.

---

## 2026-11-03 — D004: Monetary value representation

**Decision:** All monetary amounts are stored as `Decimal` (PostgreSQL `numeric(18,4)`) via Prisma — never `Float`/`Double`, never JavaScript `number` for arithmetic. Application-layer money math goes through a single `Money` value-object/utility that wraps `decimal.js`, to centralize rounding rules and currency handling.

**Reasoning:** Direct mandate from CLAUDE.md §3 ("Never use floating-point arithmetic for financial calculations").

**Status:** Confirmed (derived from non-negotiable project requirement, not a discretionary choice).

---

## 2026-11-03 — D005: Multi-tenancy model

**Decision:** Row-level multi-tenancy — every tenant-scoped table carries a `workspaceId` foreign key, enforced both at the Prisma query layer (a request-scoped tenant-context provider) and re-checked in a guard on every request. No shared mutable state is trusted to isolate tenants on its own.

**Reasoning:** CLAUDE.md §4 mandates "strict multi-tenant data isolation" as a security requirement, and §14 requires it be explicitly tested. Row-level isolation with defense-in-depth (query layer + guard) is the standard approach for this scale and is straightforward to unit-test.

**Status:** Confirmed (initial design; revisit if a dedicated-schema-per-tenant model becomes necessary at scale).

---

## 2026-11-03 — D006: Starting scope for this engagement

**Decision:** Build Phase 02 (System Foundation) and Phase 04 (Dashboard shell) first, ahead of the deeper financial/farm/land business logic in Phases 05–07.

**Reasoning:** Chosen by the project owner. Gives a working, navigable skeleton (auth, tenant/workspace model, dashboard UI matching the approved reference image) that every subsequent module plugs into, rather than building a deep vertical slice first.

**Status:** Confirmed by project owner.

---

## 2026-11-03 — D007: Flutter SDK installed via manual no-admin method

**Context:** Chocolatey install (`choco install flutter`) failed — it requires administrator elevation, which was not available non-interactively in this environment.

**Decision:** Installed the Flutter SDK (3.47.9 stable, official `storage.googleapis.com` archive) manually to `%USERPROFILE%\develop\flutter`, added to the **user** PATH (not system/admin PATH). This is Flutter's officially documented no-admin-rights install method.

**Status:** Confirmed working — `flutter doctor` shows Windows desktop and Chrome/web targets fully functional (Visual Studio Build Tools + Windows SDK were already present on this machine). Android needs `cmdline-tools` (minor, not blocking). iOS cannot be built from Windows regardless (needs macOS/Xcode) — see D001.

---

## 2026-11-03 — D008: Prisma 7 driver-adapter configuration

**Context:** Prisma 7 (installed: `prisma`/`@prisma/client` 7.10.1) removed the Rust query engine in favor of a JS query compiler, and removed the `datasource.url` field from `schema.prisma` — connection configuration moved to a `prisma.config.ts` file, and `PrismaClient` now requires an explicit driver `adapter`.

**Decision:** Added `@prisma/adapter-pg` + `pg` + `dotenv`. `backend/prisma.config.ts` holds the CLI-facing `DATABASE_URL` (for `migrate`/`studio`/`seed`); `PrismaService` constructs `PrismaClient` with `new PrismaPg({ connectionString })` built from the same env var via `ConfigService`.

**Reasoning:** This is a mandatory breaking-change migration, not a discretionary choice — Prisma 7's old `datasource.url` schema syntax simply no longer works (confirmed via `prisma generate` failing with error code P1012).

**Status:** Confirmed — `prisma generate` succeeds. Still unverified against a live database (see IMPLEMENTATION_STATUS.md blockers).

---

## 2026-11-04 — D009: 6-phase delivery plan (regrouping CLAUDE.md's 15 phases)

**Decision:** Track delivery at a coarser 6-phase granularity (see [PHASES.md](PHASES.md)) for planning/reporting, while CLAUDE.md's original 15 phases remain the authoritative scope definition. Phase 1 = CLAUDE.md Phases 01–04 (Foundation & Core Platform).

**Reasoning:** Requested by the project owner. Phases 2–6 group naturally related CLAUDE.md phases (financial core; domain modules; engagement/automation; analytics/resilience; quality/release) so progress can be reported at a size that's meaningful without losing the detailed phase definitions underneath.

**Status:** Confirmed by project owner.

---

## 2026-11-04 — D010: TOTP/MFA library — `otplib` 13.x

**Decision:** Use `otplib`'s class-based `OTP` API (`new OTP({ strategy: 'totp' })`) for MFA secret generation, `otpauth://` URI generation, and code verification.

**Reasoning:** `otplib` 13.x rewrote its API from the older `authenticator` singleton to an explicit `OTP`/`TOTP` class — the old API (`authenticator.generateSecret()`, `.keyuri()`, `.check()`) no longer exists in the installed version and was caught via a real `tsc` error, not assumed from memory. The new API is otherwise the same well-established RFC 6238 implementation used by the previous major version.

**Status:** Confirmed — `backend/src/modules/auth/mfa.service.ts`, type-checks clean.

---

## 2026-11-04 — D011: Secrets encryption — AES-256-GCM via a dedicated `EncryptionService`

**Decision:** A single `EncryptionService` (`backend/src/common/crypto/encryption.service.ts`), built on Node's built-in `crypto` module (no new dependency), provides `encrypt`/`decrypt` for any secret that must be recovered in plaintext later — currently only the MFA TOTP secret (`User.mfaSecretEncrypted`). The AES key comes from a required `ENCRYPTION_KEY` env var (32 bytes, hex), validated at boot.

**Reasoning:** CLAUDE.md §4 requires encrypting sensitive data and AI API credentials at rest. AES-256-GCM (authenticated encryption, random IV per value) is the standard choice; centralizing it in one service — rather than ad hoc `crypto` calls per feature — means Phase 11's AI/WhatsApp provider credentials can reuse the same service later instead of reinventing it.

**Status:** Confirmed — unit-testable in isolation (no DB dependency), used by `MfaService`.

---

## 2026-11-04 — D012: Step-up MFA login flow (challenge token, not account-wide session block)

**Decision:** When a user with `mfaEnabled` logs in, `POST /auth/login` returns `{ mfaRequired: true, mfaToken }` (a short-lived, purpose-scoped JWT) instead of real session tokens. `POST /auth/mfa/login` exchanges that token + a TOTP code for real access/refresh tokens. The challenge token is signed with the same JWT access secret but carries a `purpose: 'mfa_challenge'` claim that `MfaService.verifyChallenge` checks explicitly — it is rejected everywhere else, including by the normal `JwtStrategy`, since it fails that strategy's user-lookup-based validation path by design (it's never sent as a bearer token).

**Reasoning:** This is the standard, secure shape for step-up MFA (password proves identity, TOTP proves possession, neither alone issues a session) and reuses the existing JWT signing infrastructure rather than adding a second token system.

**Status:** Confirmed — type-checks clean; not yet integration-tested against a live database (see IMPLEMENTATION_STATUS.md blockers).

---

## 2026-11-04 — D013: "Sessions" are active RefreshTokens, not a separate UserDevice-backed model (yet)

**Context:** The schema has both `RefreshToken` (real, populated on every login) and `UserDevice` (defined but nothing writes to it — the client doesn't yet send device metadata beyond an optional free-text `X-Device-Id` header).

**Decision:** `GET /auth/sessions` / `DELETE /auth/sessions/:id` operate on active (non-revoked, unexpired) `RefreshToken` rows. The Flutter Settings screen's "Active sessions" section is built on this.

**Reasoning:** Building a UserDevice-backed view with friendly device names/platforms would require the client to collect and send that metadata first — a real but separate piece of work. Sessions-as-refresh-tokens is honest, fully real data (not a stub), and already gives a user the core capability (see and revoke their active logins) without blocking on that follow-up.

**Status:** Confirmed as the current scope. `UserDevice`-based enrichment remains a tracked gap (see IMPLEMENTATION_STATUS.md).

---

## 2026-11-04 — D014: Localization scope — core screens translated, not exhaustive

**Decision:** Real ARB-based localization (`flutter gen-l10n`) is wired end-to-end — `AppLocalizations`, a working language switcher in Settings, and English/Urdu translations for the login flow (including MFA challenge), sidebar navigation, dashboard title, settings section headers, and workspace creation. Deeper copy (dialog bodies in MFA/Admin screens, error message strings from the backend, module placeholder subtext) remains English-only.

**Reasoning:** Demonstrates genuine, verified (automated RTL test — see `app/test/l10n_test.dart`) localization infrastructure and covers the screens every user sees first, rather than claiming full-app translation that isn't actually done. CLAUDE.md's rule against overstating completion applies to localization coverage the same as any other feature.

**Status:** Confirmed, partial by design — see FEATURES.md for the exact boundary.

---

## 2026-11-05 — D015: Single `LedgerService.postEntry()` as the only write path to the ledger

**Decision:** Every financial record — manual entries, the Income/Expense/Transfer convenience endpoints, recurring template runs, and (when built) Phase 06/07 farm/land transactions — posts through one `LedgerService.postEntry()` method, never writes `JournalEntry`/`JournalLine` rows directly.

**Reasoning:** Centralizing balance validation (`assertBalanced`), approval-threshold routing, and receipt-code issuance in one place means every caller gets these guarantees automatically instead of each feature re-implementing (and potentially getting wrong) the double-entry invariant. This was already the stated intent in ACCOUNTING.md before any code existed — this decision confirms it held through implementation.

**Status:** Confirmed — `TransactionsService` and `RecurringService` both depend on `LedgerService` rather than touching Prisma's `journalEntry`/`journalLine` models directly.

---

## 2026-11-05 — D016: Approval threshold is a single per-workspace amount, not per-category

**Decision:** `Workspace.approvalThreshold` (nullable `Decimal`) is the only approval control. An entry whose debit total meets or exceeds it is created `PENDING_APPROVAL`; there's no per-account, per-category, or per-approver-chain configuration.

**Reasoning:** CLAUDE.md asks for "approvals" without specifying granularity. A single workspace-wide threshold is the simplest version that's still genuinely useful (catches large transactions regardless of category) and was buildable without a workflow-engine-shaped schema. Documented here as a deliberate scope boundary, not an oversight — see ACCOUNTING.md "Known simplifications."

**Status:** Confirmed as current scope; revisit if real usage shows a need for per-category rules.

---

## 2026-11-05 — D017: Recurring transactions use explicit "run now," not unattended cron

**Decision:** `RecurringTemplate.nextRunDate` exists and advances correctly on each run, but nothing posts automatically — a user (or, later, an external scheduler) must call `POST .../recurring-templates/:id/run-now`.

**Reasoning:** Unattended execution needs job-scheduler infrastructure (a cron runner, a queue, or a platform cron trigger) that doesn't exist in this environment and is out of scope for the accounting domain model itself. Building the template + manual trigger now means the data model and posting logic are correct and ready — wiring up a scheduler later is additive, not a rework.

**Status:** Confirmed as current scope — see ACCOUNTING.md "Known simplifications" and IMPLEMENTATION_STATUS.md.

---

## 2026-11-05 — D018: Cash flow report is simplified (net CASH/BANK movement only)

**Decision:** The cash-flow report sums the change in CASH/BANK-kind accounts over a period and splits it into total inflows/outflows. It does not categorize movements into operating/investing/financing activities (the standard three-section cash flow statement).

**Reasoning:** A fully categorized cash flow statement requires classifying every account (or every transaction type) into one of the three categories — a real design decision that needs domain input (e.g. is a supplier payment always "operating"? is a land purchase "investing"?) better made once Phase 07 (land) exists and real categorization needs are concrete, rather than guessed now.

**Status:** Confirmed as a documented simplification, not a hidden gap — the report's own field names ("net change," "inflows," "outflows") don't claim to be more than they are.

---

## 2026-11-05 — D019: QR receipt verification is public and minimal-disclosure

**Decision:** `GET /receipts/verify/:code` requires no authentication and returns only `{ documentNumber, memo, amount, postedAt, workspaceName }` — never the internal entry id, the account names involved, or anything else about the issuing workspace.

**Reasoning:** The entire point (matching the reference dashboard mockup's "QR Verified Receipt" card) is that a customer holding a paper/phone receipt can verify it's genuine without an account or credentials. Making it public is the feature, not a gap — but that means the response must be scoped tightly to what a receipt legitimately shows, which is why it's a dedicated minimal DTO rather than exposing the `JournalEntry` model.

**Status:** Confirmed — `ReceiptsService.verify()` hand-picks its return fields rather than serializing the Prisma model.

---

## 2026-11-04 — D020: CORS allows any localhost origin in development only

**Context:** The first live browser run failed to log in with "Could not reach the server." Root cause: `CORS_ORIGIN` was `http://localhost:5173`, but `flutter run -d chrome` serves on a different (often arbitrary) port each run, so every browser request was blocked by CORS preflight.

**Decision:** `main.ts` resolves the CORS origin per environment — when `NODE_ENV=development`, any `http(s)://localhost:<port>` or `127.0.0.1:<port>` origin is allowed via a regex; in every other environment the explicit `CORS_ORIGIN` allowlist is enforced unchanged.

**Reasoning:** Keeps production strict (no wildcard, no regex) while removing a dev-loop failure that would recur on every port change. Verified with a real preflight: `OPTIONS /auth/login` from `Origin: http://localhost:8766` now returns `204` with `Access-Control-Allow-Origin` echoed.

**Status:** Confirmed.

---

## 2026-11-04 — D021: Money display is exact and shows each account's natural balance

**Context:** The first live dashboard showed raw ledger strings (`$5000.0000`), and the Bank & Accounts screen showed Sales Income as `-5,000.00` — correct bookkeeping (credits are negative in the debit-positive ledger) but reads as a loss to a non-accountant.

**Decision:** Two client-side display helpers in `app/lib/core/accounting/money_format.dart`:
- `formatMoney()` — rounds the server's `numeric(18,4)` string to 2 places with thousands grouping using **BigInt minor-unit arithmetic, never `double`**, so even display rounding follows DECISIONS.md D004. Unit-tested, including a value beyond double precision.
- `naturalBalance()` — flips the sign for credit-normal account types (LIABILITY, EQUITY, INCOME) for display only. Stored data and every API response are unchanged.

**Status:** Confirmed — verified live (`$5,000.00`; Sales Income `5,000.00`) and by unit tests.

---

## 2026-11-04 — D022: Request validation never converts types implicitly

**Context:** A Phase 3 live test sent a weight as the JSON number `33.5` and it was accepted. `ValidationPipe` had `enableImplicitConversion: true`, which turned the number into the string `"33.5"` before the "decimal string" regex ran. The same hole existed for every money `amount`.

**Decision:** `enableImplicitConversion: false`. Money, weights and areas must arrive as strings; numbers in those fields are rejected with `400`. The only query DTO in use has string fields, so nothing relied on conversion.

**Status:** Confirmed — verified live for money, weights and land area.

---

## 2026-11-04 — D023: Marla = 272.25 sq ft (revenue standard)

**Context:** Land area conversions need a marla size. Punjab revenue records (agricultural land) use 272.25 sq ft (1 kanal = 20 marla = 5,445 sq ft; 1 acre = 8 kanal = 43,560 sq ft). Many urban housing schemes use 225 sq ft.

**Decision:** 272.25 sq ft, since this platform's land module targets agricultural land. Area is stored canonically in sq ft next to the user's original value and unit, so a future per-workspace marla setting can recompute display values without data loss.

**Status:** Confirmed as the default — **business owner to confirm** whether any of their land is measured in 225 sq ft marla.

---

## 2026-11-04 — D024: The ledger checks ownership of every record an entry references

**Context:** Building animal/land tags exposed that `LedgerService.postEntry` connected accounts and contacts by id without checking their workspace: a member of workspace B could post into workspace A's account.

**Decision:** Before posting, every referenced account (must also be active), contact, animal and land parcel is counted with `workspaceId` in the filter; any mismatch is `400` without revealing whether the foreign id exists. This sits in the single write path, so income, expense, transfer, manual, approved and recurring entries are all covered.

**Status:** Confirmed — verified live.

---

## 2026-11-04 — D025: Documents are stored encrypted on local disk; type is sniffed, not trusted

**Context:** Phase 08 needs private file storage now; cloud providers are Phase 10.

**Decision:** Files are encrypted with the existing AES-256-GCM key (`EncryptionService.encryptBuffer`) and written under `STORAGE_DIR/<workspaceId>/<uuid>.bin`; the database keeps only metadata and a SHA-256 of the plaintext. Only JPEG, PNG, WEBP and PDF are accepted, detected from magic bytes (SVG/HTML are excluded as script carriers). Limit 10 MB. The storage layer is isolated in `DocumentsService` so an S3-compatible or cloud backend can replace the disk calls in Phase 10.

**Status:** Confirmed. Note: `STORAGE_DIR` must be included in backups (Phase 10) — losing it loses the files, and losing `ENCRYPTION_KEY` makes them unreadable.

---

## 2026-11-04 — D026: Migrations are generated with `migrate diff` in non-interactive shells

**Context:** `prisma migrate dev` refuses to run without an interactive terminal (the automation environment).

**Decision:** Generate SQL with `prisma migrate diff --from-config-datasource --to-schema prisma/schema.prisma --script` into a new timestamped folder, review it, then apply with `prisma migrate deploy`. The result is an ordinary migration folder, identical in effect to `migrate dev`.

**Status:** Confirmed — used for `20261104120000_phase3_farm_land_documents`.

---

## 2026-11-04 — D027: In-process scheduler for reminders, email delivery and daily backups

**Decision:** `@nestjs/schedule` runs notification rules every 10 minutes, the email worker every minute, and backups daily at 02:00 inside the backend process. One instance is assumed; the per-user `dedupeKey` (reminders) and the conditional claim on each delivery make a second instance safe anyway.

**Status:** Confirmed. A dedicated job runner (queue) can replace it when there are many workspaces.

---

## 2026-11-04 — D028: Email via SMTP is optional; push waits for Firebase

**Decision:** Email uses any SMTP server configured in `SMTP_*`; without it, email options are hidden/disabled and nothing pretends to send. Push notifications are not built: they need a Firebase project (and Apple push credentials), which are the owner's accounts.

**Status:** Confirmed.

---

## 2026-11-04 — D029: Backups restore only into a new workspace

**Context:** "Verify integrity before restoration" and immutable posted records rule out overwriting a live workspace.

**Decision:** A restore creates a brand-new workspace: every row gets a new id with all references remapped, in one transaction; files are re-encrypted; receipt verification codes (globally unique) are not copied. Backups are encrypted with a key derived (HKDF) from `ENCRYPTION_KEY`, so they can only be restored on a server with the same key. Restoring an uploaded file requires being OWNER of the source workspace (or Super Admin Owner), so a leaked file is useless to other accounts.

**Status:** Confirmed — verified live (identical trial balance and P&L after restore, original untouched).

---

## 2026-11-04 — D030: AI = Claude via the official SDK, drafts only

**Decision:** Anthropic Claude through `@anthropic-ai/sdk`, default model `claude-opus-5-5` (owners can choose Sonnet/Haiku 5.5), structured JSON output, effort `low` (short extraction), and Anthropic's server-side refusal fallback (`fallbacks: "default"`). Keys are per workspace, encrypted, tried in priority order (failover) with monthly limits. The model's output is untrusted: every id is checked against the workspace's records and the result is only ever a PENDING draft. Other vendors plug in behind the same provider call.

**Status:** Built; verified with real (rejected) calls. **Needs a real API key to verify successful extraction.**

---

## 2026-11-04 — D031: Draft approval reuses the manual-entry services and is claimed atomically

**Decision:** Approving a draft validates it with the same DTOs and calls the same services as manual entry (so the ledger, approval threshold and tenant checks apply). `PENDING → APPROVED` is one conditional update; if creating the record fails the draft returns to PENDING.

**Status:** Confirmed — three simultaneous approvals posted exactly one entry.

---

## 2026-11-04 — D032: WhatsApp via the official Cloud API, linked phones only

**Decision:** Meta's WhatsApp Business Cloud API. Webhooks are accepted only with a valid `X-Hub-Signature-256` over the raw body (constant-time compare). A phone is trusted only after the user sends a one-time code (hashed, 15 minutes, 5 attempts). Text messages become drafts through the AI pipeline; voice notes get a "text only" reply until a speech-to-text provider is chosen. Replies are best-effort and logged.

**Status:** Built; verified with signed test webhooks and real (rejected) Graph API calls. **Needs a Meta Business account, a number and a public HTTPS URL to go live.**

---

## 2026-11-04 — D033: Field-level errors travel in `details`

**Decision:** The global error filter puts class-validator messages, or a service's explicit `errors` list, into `details`. The Flutter error helper shows `message` plus `details`, and ignores the generic "Bad Request Exception" text.

**Status:** Confirmed.

---

## 2026-11-04 — D034: The launcher's web server always revalidates

**Context:** Flutter's `main.dart.js` has no content hash; a one-hour cache kept users on the old app after a rebuild.

**Decision:** `Cache-Control: no-cache` with an ETag (size + modified time); unchanged files return 304.

**Status:** Confirmed.

---

## 2026-11-04 — D035: Workspace lists include the caller's role

**Decision:** `GET /workspaces` returns `myRole` per workspace so the app can show owner/admin controls. It only affects what is shown; every route still checks permissions on the server.

**Status:** Confirmed.

---

## 2026-11-04 — D036: Financial report endpoints are FINANCE_VIEWERS-only

**Context:** Building the Phase 12 analytics module's role table (`REPORT_ACCESS`) against the *existing* Phase 2 `reports.controller.ts` (Profit & Loss, trial balance, cash flow) exposed that those endpoints had never had a `RolesGuard` — any workspace member, including STAFF/VIEWER, could read full financial reports.

**Decision:** `reports.controller.ts` now requires `RolesGuard` + `@Roles(...FINANCE_VIEWERS)` (OWNER/ADMIN/MANAGER), the same rule the new `/analytics/*` endpoints use for `financial-summary`/`balance-sheet`/`trial-balance`/`land`. STAFF and VIEWER can still see farm-only reports (`FARM_REPORT_VIEWERS`); only OWNER/ADMIN can see the audit log (`AUDIT_VIEWERS`).

**Reasoning:** Financial detail (account balances, income/expense by category) is not something every workspace member should see by default — consistent with how `animalId`-tagged profit is already hidden from STAFF elsewhere (D024's ownership checks address a different gap: cross-tenant access, not cross-role visibility within a tenant).

**Status:** Confirmed. Verified live: a STAFF token gets `403` on both the new analytics endpoint and the pre-existing P&L endpoint; an OWNER/ADMIN/MANAGER token succeeds on both.

---

## 2026-11-04 — D037: Idempotency keys, not server-side request deduplication by content

**Context:** A client that submits a write (income/expense/etc.) and loses the response before it arrives — a dropped connection, a timeout — cannot tell whether the write actually posted. Retrying blindly risks posting it twice; not retrying risks losing it if it never posted.

**Decision:** The client generates a stable key per logical write attempt (`Idempotency-Key` header, 8–100 chars) and sends the *same* key on every retry of that same attempt. The server caches `(user, key) → (request hash, response)` for 7 days: a retry with a matching key and matching body replays the cached response; a matching key with a *different* body is rejected `422` (a key is a promise about one specific request, never silently reused for a different one); a request that failed before completing does not consume its key, so a corrected retry still succeeds.

**Reasoning:** Deduplicating by request content alone (e.g. "same amount + same accounts within N seconds") is unreliable — two genuinely separate 500.00 expenses to the same account in the same minute are a normal occurrence, not a duplicate. A client-generated key makes "this is the same attempt" an explicit, unambiguous signal instead of a heuristic guess.

**Status:** Confirmed. Verified live (`reports-sync.e2e.mjs`): replay returns the identical entry id; 5 concurrent submissions with one key post exactly once; a malformed key is rejected `400`; keys are scoped per user.

---

## 2026-11-04 — D038: Optimistic concurrency (`If-Match`/412) over last-write-wins, for editable records

**Context:** `Animal` and `LandParcel` have a handful of mutable fields (health status, lease status) that two people could edit around the same time — the offline outbox in particular can retry an edit well after it was queued, by which point the record may have changed.

**Decision:** The client sends the record's `updatedAt` (from its last read) as an `If-Match` header on `PATCH`. If the server's current `updatedAt` doesn't match, the request is refused `412 Precondition Failed` and nothing is applied; the client reloads and the user retries deliberately. This is why the Flutter offline write-outbox (OFFLINE_SYNC.md) deliberately never queues *edits* — only new writes (income/expense/transfer/weight/health) go through the outbox; a status change is sent immediately or not at all, so a queued-then-stale edit can never silently apply.

**Reasoning:** Last-write-wins would satisfy CLAUDE.md's letter ("never silently overwrite a posted financial record" — these aren't posted financial records) but violates its spirit for any shared mutable state: a queued offline edit landing minutes later and silently erasing someone else's more recent change is exactly the kind of silent overwrite the project is trying to avoid everywhere, not only in the ledger.

**Status:** Confirmed. Verified live on both `Animal.update` and `LandParcel.update`: a stale `If-Match` is refused `412` and the current value is unchanged; a current `If-Match` succeeds.

---

## 2026-11-04 — D039: Hand-written OOXML Excel exporter instead of `exceljs`

**Context:** `exceljs` (evaluated for the Phase 12 Excel export) pulls in `archiver`/`archiver-utils`, which in turn pull in vulnerable transitive versions of `minimatch` and `uuid` — `npm audit` flagged them.

**Decision:** Excel export is a small, fully hand-written `.xlsx` writer (`backend/src/modules/analytics/exporters/xlsx.exporter.ts`) built on Node's built-in `zlib` (`deflateRawSync`/`crc32`) for the OOXML zip container — no external dependency at all for this feature.

**Reasoning:** CLAUDE.md §2 ("avoid unnecessary dependencies") and §4 (security) both point the same direction here: the feature's actual requirement — one worksheet per report section, frozen header row, money/decimal number formats, bold totals — is small enough that writing it directly removes an entire dependency tree (and its future vulnerabilities) rather than trading one set of CVEs for a pinned, audited version that will drift again.

**Status:** Confirmed. `npm audit --omit=dev`: 0 vulnerabilities. Output independently validated by opening generated files with Python's `openpyxl` (not just checking that bytes were produced).

---

## 2026-11-04 — D040: KPI card label text is solid white, not `white70`

**Context:** A Phase 14 accessibility pass computed WCAG contrast ratios for every color pair in `AppColors`. The dashboard's KPI cards (`kpi_card.dart`) render their label ("Income", "Expenses", "Net Profit", "Bank Balance") in `Colors.white70` at 13px/w500 over the four accent colors (`incomeGreen`/`expenseRed`/`profitBlue`/`balancePurple`) — measured contrast 2.30–2.88:1, below even the 3:1 minimum for large text, let alone the 4.5:1 required for text this size.

**Decision:** The label now renders in solid `Colors.white`, raising contrast to 3.18–4.55:1 depending on the card color. The bold 22px value text was already solid white and already passed the large-text 3:1 threshold.

**Known remaining gap:** Solid white still falls short of the full 4.5:1 normal-text threshold on `incomeGreen` (3.18:1), `accentBlue` (3.21:1), `profitBlue` (3.68:1) and `expenseRed` (3.91:1) — only `sidebarNavy`/`primaryBlue`-family combinations clear 4.5:1 outright. Reaching full AA for this label at its current size would require either darkening the four accent colors or enlarging/bolding the label past the "large text" threshold (~18.7px bold) — both are visual-design changes to the approved reference palette, out of scope for this QA pass. Tracked as a follow-up for a dedicated design/accessibility pass, not silently left undocumented.

**Also checked, no change needed:** `AppColors.warning` is defined but not referenced anywhere (its 2.15:1 contrast on white is moot). `AppColors.borderLight`/`borderDark` (1.23:1 on their card background) are used for dividers, card outlines, and the *unfocused* input-field border, where Material's filled background already provides most of the boundary cue; flagged for the same future design pass rather than changed blindly here, since `dividerColor` feeds the entire app's visual language.

**Status:** Confirmed (the label fix). The remaining gap and the border-color question are open follow-ups, not silently dropped — see FEATURES.md/IMPLEMENTATION_STATUS.md Phase 6.

---

## 2026-11-04 — D041: `JwtStrategy` rejects any token carrying a `purpose` claim

**Context:** A Phase 14 security sweep found that the MFA challenge token (`MfaService.issueChallenge`, payload `{sub, purpose: 'mfa_challenge'}`, signed with the same `jwt.accessSecret` as a real access token) worked as a full bearer token on every protected route. `JwtStrategy.validate()` only ever read `payload.sub` — it never checked `purpose` — so a stolen or logged challenge token (issued the instant a password is correct, *before* the TOTP code is checked) granted complete account access, bypassing MFA entirely. SECURITY.md had documented the intended behavior ("the challenge token is rejected everywhere else") but the code didn't actually implement that check outside `MfaService.verifyChallenge` itself.

**Decision:** `JwtStrategy.validate()` now throws `UnauthorizedException` immediately if the decoded payload carries a `purpose` claim at all, before even looking up the user. Real access tokens are signed with `{sub, email}` only and never carry `purpose` (verified: the only other `purpose`-carrying token in the codebase is the MFA challenge token itself), so this closes the bypass with no effect on normal sessions.

**Reasoning:** This is the textbook risk of two token types sharing one signing secret and one verification path: the JwtStrategy's job is "is this signature valid," not "is this *token* allowed to do this" — the second question needs an explicit claim check, which this adds as a blanket rule (reject any purpose-scoped token as a bearer token) rather than special-casing `mfa_challenge` specifically, so any *future* purpose-scoped token (e.g. a password-reset token) is safe by default without remembering to update this guard again.

**Status:** Confirmed. Verified live (`backend/scripts/e2e/security-qa.e2e.mjs`): an MFA challenge token used as `Authorization: Bearer <mfaToken>` against `GET /auth/me` now returns 401 (previously 200). Regression: `jwt.strategy.spec.ts` (3/3) plus the full existing auth/MFA live suite still passes.

---

## 2026-11-04 — D042: `CORS_ORIGIN` is a required, validated environment variable outside development

**Context:** The same Phase 14 sweep found `main.ts`'s `resolveCorsOrigin()` fell back to `true` (allow every origin) whenever `CORS_ORIGIN` was unset outside development — and `CORS_ORIGIN` wasn't in `env.validation.ts`'s schema at all, so nothing would have caught a production deploy that forgot to set it. Every *other* required secret (`JWT_ACCESS_SECRET`, `ENCRYPTION_KEY`, ...) already fails the app's boot rather than running half-configured; CORS was the one exception.

**Decision:** `env.validation.ts` now requires `CORS_ORIGIN` whenever `NODE_ENV !== 'development'` (`@ValidateIf`), with a message that says why. `main.ts`'s fallback changed from `?? true` (wildcard-allow) to `?? []` (deny-all) as defense in depth, since validation should make that branch unreachable in practice.

**Reasoning:** Matches this project's existing fail-fast posture (CLAUDE.md §4) instead of being a silent exception to it — a missing production secret should stop the app from starting, never quietly relax a security control.

**Status:** Confirmed. `env.validation.spec.ts` (3/3): development doesn't require it (D020's any-localhost rule applies instead), production without it throws, production with it starts normally.

---

## 2026-11-05 — D043: The dashboard matches the reference mockup's real functionality, not its marketing flourishes

**Context:** Rebuilding the dashboard against `Tangent Smart Manager Dashboard.png` (the originally approved reference image). That image is a marketing/concept render: alongside real-looking cards it also shows a phone mockup and a promotional side panel ("Your Smart Life, Our Priority"), a calculator tile, a voice-command tile, a row of record-type templates (Sales Invoice, Purchase Invoice, ...), a specific fabricated QR-verified receipt (a named client, a specific amount), and an Admin Control Panel full of feature on/off toggles (AI Assistant, Multi-Client System, Advanced Reports, ...).

**Decision:** Rebuilt every panel that maps to a real, already-built feature (KPI cards, a real Financial Overview chart, an expanded real Quick Actions grid, a real inline Notifications panel, Recent Transactions, Goat Farm stats, Cloud Backup Status) to match the mockup's layout and visual weight. Left out, deliberately: the phone mockup and promotional panel (not an app screen at all), the calculator and voice-command tiles (no such feature exists anywhere in the app), the record-templates row (TEMPLATES.md: not built), the specific demo QR receipt (would be fabricated data on a real dashboard), the Admin Control Panel's feature toggles (ADMIN_CONSOLE.md: feature flags/API settings/themes/logs are not built — only workspace/user activation and global roles are, and those already have their own real screen), and the four cloud-provider icons on the backup card (BACKUP_STORAGE.md: Drive/OneDrive/Dropbox/S3 adapters are not built — only local disk storage is).

**Reasoning:** CLAUDE.md §2 is explicit: never introduce mock functionality into production modules, never placeholder a completed feature. A toggle that doesn't toggle anything, or a receipt that was never actually issued, would be exactly that — regardless of how closely it matched a reference image. The instruction to "make it match the image" is satisfied by matching its genuine structure and style with genuine data, not by copying content that has nothing behind it.

**Status:** Confirmed. Verified live in Chrome against the real backend and database: KPI cards, Financial Overview chart (period switch verified: This month/Last 3 months/This year all fetch and render), Quick Actions (all 6 tiles call the real feature they name), Notifications panel, Recent Transactions table, Goat Farm stats, Cloud Backup Status badge — no console errors. `flutter analyze` 0 issues, `flutter test` 63/63.

---

## 2026-11-05 — D044: Docker install succeeded; its WSL2 backend is blocked on a BIOS setting, not software

**Context:** Attempting to set up this machine for Phase 15's Docker-based deployment prep. This session has no administrator token (confirmed: `IsInRole(Administrator)` is `False`, and even a read-only `Get-WindowsOptionalFeature` query fails with "requires elevation"). Despite that, `winget install Docker.DockerDesktop` and `wsl --install --no-distribution` both completed successfully (exit 0) — evidently neither needed an interactive elevation prompt in this environment. `wsl --status` afterward reported: "WSL2 is unable to start since virtualization is not enabled on this machine... ensure virtualization is turned on in your computer's firmware settings." `Get-CimInstance Win32_ComputerSystem` confirms this is a real Dell OptiPlex 7010 desktop (not a VM), a model generation where Intel VT-x commonly ships disabled in BIOS by default.

**Decision:** No further software action is possible here — enabling CPU virtualization (Intel VT-x) requires physically rebooting into BIOS/UEFI setup (on Dell desktops, typically F2 at boot) and enabling it there, then restarting Windows. This is recorded as the single concrete blocking step for Phase 15's Docker work, rather than a vague "Docker isn't installed" note.

**Status:** Open — needs the machine's owner to perform the BIOS change; nothing else in Phase 15's Docker prep (Dockerfile, docker-compose.yml, the CI workflow) is blocked on this specifically, since CI runs on GitHub's own runners, not this machine.

---

## 2026-11-05 — D045: Device metadata is client-reported and optional, joined by the same `deviceId` the session already carries

**Context:** "Active sessions" (`/auth/sessions`) showed only an opaque `deviceId` — real device/session management (FR-3.5) needs a friendly name and platform. A `UserDevice` table already existed in the schema for this but was never wired to anything, and had no column linking it back to a `RefreshToken.deviceId`.

**Decision:** The Flutter client generates a stable per-install id once (`core/api/device_info.dart`, stored via the existing secure `TokenStorage`) and reports it plus a platform-derived name (`defaultTargetPlatform`/`kIsWeb` — never `dart:io`'s `Platform`, which doesn't compile for the web build target) on every request via `X-Device-Id`/`X-Device-Name`/`X-Device-Platform` headers. `AuthService.issueTokens` upserts a `UserDevice` row (added `deviceId` column, `@@unique([userId, deviceId])`) only when all three are present; `listSessions` left-joins on that id. A session from before this existed, or from a client that omits the headers, simply shows the raw `deviceId` (or "Unknown device") — never an error.

**Reasoning:** No new dependency (`device_info_plus` would give a real model name but adds a plugin this project otherwise doesn't need) and no breaking change to existing sessions. Headers rather than a login-body field, to match the existing `X-Device-Id` convention and so refresh/other calls can carry the same identity without threading it through every DTO.

**Status:** Confirmed. Verified live: a session carries the exact name/platform sent at login; a session from a login with no device headers (or predating this change) degrades to `null`/`null` rather than erroring.

---

## 2026-11-05 — D046: Every money field returned by the API is Money-formatted, even ones that were never user-facing before

**Context:** Building the Budgets/Recurring Templates Flutter screens surfaced that `Budget.amount` and `RecurringTemplate.amount` were returned as whatever Prisma's `Decimal` JSON serialization happened to produce (e.g. `"1000"` instead of `"1000.0000"`) — the only money fields in the whole API that hadn't been routed through `Money.toFixed(4)` before being sent, because until now nothing displayed them directly.

**Decision:** `BudgetsService`/`RecurringService` now map every response through a small `withExactAmount()` helper (`Money.from(...).toFixed(4)`) before returning it — create, list, and the nested budget inside `getProgress`.

**Reasoning:** DECISIONS.md D004's rule ("never float, always exact") is about more than storage — an inconsistently-formatted decimal string is a smaller version of the same risk: a client that assumes a fixed 4-decimal shape (as every other money field in this API already guarantees) could parse `"1000"` incorrectly. Found by a live E2E assertion expecting the established shape, not by inspection — a reminder that the Flutter side exercising a backend response for the first time is itself a useful check.

**Status:** Confirmed. `completeness.e2e.mjs` asserts the exact 4-decimal form on both endpoints.

---

## 2026-11-05 — D047: Animal profile photo reuses the existing Attachment pipeline instead of a new upload path

**Context:** Request to add animal photos. The app already has a generic, encrypted, authenticated attachment system (`Attachment`/`AttachmentModule.ANIMAL`) for arbitrary animal documents.

**Decision:** Added `Animal.photoAttachmentId String? @unique`, a one-to-one relation to `Attachment` (`onDelete: SetNull`). No new upload endpoint: the client uploads an image via the existing `POST /workspaces/:id/attachments` (module=ANIMAL, recordId=animal.id), then `PATCH`es the animal with `{ photoAttachmentId }`. The service (`AnimalsService.assertPhotoAttachment`) requires the referenced attachment to belong to this workspace, be `module=ANIMAL`, and have `recordId` equal to this animal's id — an attachment can't be "borrowed" as another animal's or a GENERAL document's photo. `photoAttachmentId: null` clears it.

**Reasoning:** No parallel photo-storage/encryption/download pipeline to maintain; the photo is always one of the animal's own already-authorized documents. `onDelete: SetNull` means deleting the chosen attachment (e.g. from "Photos & documents") never blocks the delete — it just un-sets the profile photo.

**Status:** Confirmed. Live E2E (`scripts/e2e/animal-photo.e2e.mjs`, 11/11 passing) covers set/clear/cross-animal-rejection/GENERAL-rejection/SetNull-on-delete. Flutter: `AnimalPhotoAvatar` (detail screen, tap to change) and `AnimalThumbnail` (herd list row) both fetch bytes via the existing authenticated `attachmentBytesProvider`.

---

## 2026-11-05 — D048: Staff tab — any active member may list members; only OWNER/ADMIN may change a role or remove someone

**Context:** Request to add a "Staff" tab. The workspace already had `inviteMember`; listing/role-change/removal didn't exist yet.

**Decision:** `GET /workspaces/:id/members` (list) requires only `WorkspaceGuard` (any active member may view who else has access). `PATCH /workspaces/:id/members/:membershipId/role` and `DELETE /workspaces/:id/members/:membershipId` require `RolesGuard` + `@Roles('OWNER','ADMIN')`. OWNER is excluded from `UpdateMemberRoleDto`'s assignable roles (ownership transfer is out of scope, a separate sensitive operation) and from both endpoints' targets (the owner's own role can't be changed and the owner can't be removed through this route). A caller can't change or remove their own membership either, regardless of role. Removal is `isActive: false`, never a hard delete, so tagged history survives.

**Reasoning:** Matches every other "removal" in this codebase (accounts, workspaces, users) — soft-deactivate only. Blocking self-modification avoids a caller locking themselves out or orphaning the workspace by accident.

**Status:** Confirmed. Live E2E (`scripts/e2e/workspace-members.e2e.mjs`, 16/16 passing). Flutter: `StaffScreen` (new `/staff` sidebar tab) — read-only for everyone, role-change/remove controls only for OWNER/ADMIN callers viewing someone else's row.

---

## 2026-11-05 — D049: Admin Console's Workspaces/Users tabs resolve detail server-side rather than the client making N follow-up calls

**Context:** Request to make the Admin Console show "all details" (sari details). `AdminService.listWorkspaces`/`listUsers` returned only the bare row (name, active flag, raw member count).

**Decision:** `listWorkspaces` now includes each workspace's active memberships (to compute an owner email/name and a role breakdown like `{OWNER: 1, STAFF: 2}`) plus `_count` of animals/land parcels/journal entries, all in one query. `listUsers` now includes each user's active memberships (to list every workspace they belong to and their role there) in one query. No new endpoints — same two routes, richer payload.

**Reasoning:** The Admin Console is read by a human super admin skimming a list; computing the summary server-side (one query with `include`) is simpler and cheaper than having the Flutter client fire a follow-up request per row to resolve "who owns this" or "what workspaces does this user have."

**Status:** Confirmed. Verified live against the real database (`node -e` fetch of both endpoints showing the new fields); full `completeness.e2e.mjs` system-log suite (which shares `AdminService`) still 23/23.

---

## 2026-11-05 — D050: A second selectable theme ("Professional") added alongside "Modern Blue," which stays the default

**Context:** Request that the existing ("basic") design stay as it is, with a second, more professional-looking design also available — not a replacement.

**Decision:** `AppThemeVariant` enum (`modernBlue`, `professional`) replaces the old single `AppTheme.light()/dark()` pair. Each variant builds its own `ThemeData` (seed color, surface/card/border/text colors, card/input corner radius, headline weight) and attaches its own `AppBrandColors` — a `ThemeExtension` carrying the colors that used to be hardcoded `AppColors.*` constants directly in widget code (sidebar, sidebar-active, income/expense/profit/balance). "Professional" is charcoal sidebar + deep emerald primary + muted gold for the profit KPI/chart line, sharper corners (10px cards/6px inputs vs Modern Blue's 16px/10px) and bolder headlines (w800 vs w700) — a deliberately more formal, enterprise-financial look. `themeVariantProvider` (same in-memory-only pattern as the existing `localeProvider` — not yet persisted across restarts) drives `MaterialApp.router`'s `theme`/`darkTheme`; a new "Appearance" section in Settings (`AppearanceSection`, mirroring `LanguageSection`'s pattern) lets the user pick either, with a live two-color swatch preview per option. Defaults to `modernBlue`, so nothing changes for anyone who doesn't open Settings.

**Reasoning:** The 6 call sites that referenced `AppColors.incomeGreen` etc. directly (dashboard KPI cards, the shared trend chart, the Reports screen's legend) would have kept showing Modern Blue's colors even after switching variants if left as plain static constants — `ThemeExtension` is the idiomatic Flutter mechanism for exactly this ("a themeable value with no built-in `ThemeData` field"), and it's a lookup (`AppBrandColors.of(context)`), not a new state-management layer.

**Status:** Confirmed by static verification — `flutter analyze` clean, all 67 Flutter tests pass (including `widget_test.dart`, which boots the app through `themeVariantProvider`, and `reports_screen_test.dart`, which exercises the now-dynamic `TrendLegend`/chart colors). Not yet confirmed by an actual live browser click-through of the Appearance selector — do that before calling this fully verified.

---

## 2026-11-05 — D051: Dashboard gains Land Records and Team widgets, no new backend endpoints

**Context:** Request that the dashboard show "all details" (tamam details) — at the time it had KPIs, Recent Transactions, Notifications, Goat Farm, and (owners/admins) Backup Status, but nothing summarizing Land Records or who has access to the workspace.

**Decision:** Two new cards, same style as the existing `GoatFarmCard`: `LandRecordsCard` (parcel count, owned/leased breakdown, net P&L from the existing `reports/profitability` endpoint, upcoming lease expirations within 60 days) and `TeamSummaryCard` (active-member count by role, from the Staff tab's own `GET /workspaces/:id/members`, linking to `/staff`). Both reuse existing endpoints — `land.controller.ts`'s list/profitability routes have no role restriction beyond workspace membership, so `LandRecordsCard` is shown to every member, same as `GoatFarmCard`; `TeamSummaryCard` likewise.

**Reasoning:** No new backend work needed — every figure on both cards was already served by an existing endpoint for its own screen (Land Records, Staff tab); the dashboard just surfaces a summary of each, matching the pattern already established by `GoatFarmCard`/`BackupStatusCard`. Kept strictly to real data per the project's standing no-mock-data rule (DECISIONS.md D043) — no placeholder figures while a provider loads (loading/error states shown instead).

**Status:** Confirmed by static verification — `flutter analyze` clean, all 67 Flutter tests pass. Not yet confirmed by an actual live browser view of a workspace with land parcels and multiple staff members — do that before calling this fully verified.

---

## 2026-11-06 — D052: Dashboard redesign — Income/Expenses-only KPIs and chart; sidebar trimmed to built features; 4 requested modules deferred, not stubbed

**Context:** A detailed redesign request specified an exact 12-item sidebar (Dashboard, Goat Farm, **Agriculture**, **Household**, **Dairy Farm**, Staff, **Utility Bills**, Reports & Analytics, Customers & Suppliers, Bank Accounts, **Advanced Features**, Settings) plus Notifications, dashboard KPI cards showing only Income/Expenses (removing Net Profit and Bank Balance), and a trend chart showing only Income vs Expenses (no Profit line). Four of the bolded items (Agriculture, Dairy Farm, Utility Bills, Advanced Features) do not exist anywhere in this codebase — no schema, no backend, no screen; "Household" exists only as an unbuilt `ModulePlaceholderScreen`. The request itself also said "no mock data, only real data from backend," which rules out adding those 4 as dead sidebar links with nothing behind them.

**Decision (confirmed with the user via two clarifying questions before implementing):**
1. **Dashboard KPIs**: `_KpiRow`/`_loadingKpis` now show only Total Income and Total Expenses — Net Profit and Bank Balance cards removed. `_KpiGrid`'s column count is now `min(cards.length, maxCols)` so 2 cards don't look stranded in a 4-column grid built for 4.
2. **Chart**: `MonthlyTrendChart` gained a `showNet` flag (default `true`, so the Reports screen's own chart is unchanged); `FinancialOverviewCard` (dashboard only) passes `showNet: false` and drops the "Profit" legend. Dashboard's default trend period changed to "Last 3 months" (was "This month") to match the request.
3. **Sidebar**: `sidebarNavItems` now lists only: Dashboard, Goat Farm, Staff, Reports & Analytics, Customers & Suppliers, Bank & Accounts, Settings, Notifications — matching the requested order for every item that has a real screen. My Records, Land Records, Inventory, and AI Assistant (all real, already-built, tested features) move to a new `hiddenFromMainMenu` list — still reachable by direct route, the dashboard's own cards, and Global Search (which now indexes both lists), just no longer in the main menu, per the user's explicit choice when asked. Agriculture, Household, Dairy Farm, Utility Bills, and Advanced Features are **not** added to either list — they stay fully absent until each is built as a real module (schema + backend + Flutter), per the user's explicit choice to do dashboard polish now and build those one at a time later, never as placeholder/mock entries.
4. **Add New menu**: gained a "Staff member" entry (reuses the Staff tab's invite flow). The three near-duplicate "Invite a member" dialogs (Staff tab, dashboard Quick Actions, this new entry) were consolidated into one shared `showInviteMemberDialog` (`features/staff/presentation/widgets/invite_member_dialog.dart`).

**Reasoning:** Honoring "remove all others" from the sidebar literally while also honoring "no mock data" for the 4 missing modules are two different kinds of request (menu layout vs. feature existence) — conflating them would mean either hiding working features or inventing fake ones. Asking kept both intact without guessing. The dialog consolidation is a straightforward simplification surfaced while wiring the new entry point, not a separate ask.

**Status:** Confirmed by static verification — `flutter analyze` clean, all 67 Flutter tests pass. Live visual confirmation of the reordered sidebar and simplified dashboard is still pending an actual browser look.

---

## 2026-11-06 — D053: Second dashboard redesign pass — "+Add New" removed, Financial Report + Tips, 3 cards dropped, workspace rename added; role-selector login and 3D charts declined

**Context:** A follow-up redesign request, confirmed with the user via three clarifying questions before implementing (see conversation): (1) login should NOT let the user pick their own role from a dropdown (a real account-takeover-adjacent risk — anyone could just select "Super Admin"); role stays server-determined, exactly as already built. (2) a literal "3D" chart was declined — no good Flutter 3D charting option exists, and a faked-3D bar chart makes financial figures harder to read, which cuts against the request's own "no clutter" instruction; a premium **2D** chart (gradient fill, curved lines, animation, interactive tooltips) was built instead. (3) Staff Task Assignment, Customer/Supplier delivery-tracking notifications, and an admin-curated "Top 3 Businesses — Tips & Updates" CMS section are all genuinely new backend modules (none exist today) — deferred, not stubbed, same reasoning as D052.

**Decision:**
1. **Top bar**: `UniversalAddButton` removed entirely (dead file deleted) — the request explicitly said no Add button on the dashboard; every module already has its own Add/Record/Invite entry point, so nothing is actually harder to reach.
2. **Financial Report** (renamed from "Financial Overview"; file and class renamed to match — `financial_report_card.dart`/`FinancialReportCard`): `MonthlyTrendChart` gained curved lines, a gradient area fill under each line, and `LineTouchTooltipData` for interactive tooltips (shared with the Reports screen, which gets the same visual upgrade for free). A new "Tips" strip (`_computeTips` in the same file) shows up to 4 short insight cards — biggest expense category, biggest income category, and month-over-month % change in income/expense — every one computed from the exact `profitAndLoss`/`trend` data already fetched for the chart, never a hardcoded string.
3. **Dropped from the dashboard**: Land Records, Team, and Backup Status cards (all added just one day earlier, in D051) — their widget files were unused afterward and deleted rather than left dead. Backup itself is untouched (still in Settings); Land Records and Team remain reachable via Search/Staff tab/direct link, same treatment as My Records etc. in D052.
4. **Workspace rename**: added `PATCH /workspaces/:id` (`UpdateWorkspaceDto`, OWNER/ADMIN + `WorkspaceGuard`/`RolesGuard`, audited as `workspace.update`) — there was previously no way to rename a workspace at all. `WorkspaceSwitcher` now always shows the current workspace's name (previously `SizedBox.shrink()` when there was only one workspace — the "Chawli Farms selector" the request described was actually invisible before this fix) and offers a "Rename workspace" action to OWNER/ADMIN. Used to rename the seed workspace from "Obaid Goat Farm" to "Chawli Farms" per the request — a plain data update via the new endpoint, not a code string anywhere (confirmed: that name was never hardcoded in the Flutter app).

**Reasoning:** Each of the three declined/deferred items maps to a standing project rule, not a one-off judgment call: role selection at login would violate "never trust role from client" (NFR-4/CLAUDE.md §4); a gimmick 3D chart would violate "no clutter" from the request's own style section; and the three missing modules would violate "never mock data" if stubbed. The Tips strip stayed in scope (unlike D052's deferred CMS section) because it needed zero new backend work — it's arithmetic over data already on screen.

**Status:** Confirmed by static verification — backend `npx tsc --noEmit` clean, 104/104 backend unit tests pass, `flutter analyze` clean, 67/67 Flutter tests pass. Live-verified: the rename endpoint (403 for a non-member, 200 + persisted name for OWNER) and the actual rename to "Chawli Farms" against the real database. Not yet visually confirmed in a live browser.

---

## 2026-11-06 — D054: Staff Task Assignment — new `ACCOUNTANT` role, `StaffTask` model, reuses the existing Notification system rather than building a second one

**Context:** Request to build full task assignment (assign/edit/delete/reassign, forward-only status Pending→In Progress→Done, filters, search) plus dashboard "Staff Notifications," with a 4-tier permission table (Super Admin/Admin/Accountant/Staff) that named a role — Accountant — not yet in the system. Confirmed with the user first (AskUserQuestion) that Accountant should be a real new `WorkspaceRole` enum value rather than reusing VIEWER, since research showed VIEWER is excluded from financial-report/account reads today (`FINANCE_VIEWERS = ['OWNER','ADMIN','MANAGER']`, `reports.controller.ts`/`record-roles.ts`) — it could not have silently doubled as "view-only accountant" without a permission change anyway.

**Decision:**
1. **Schema**: `WorkspaceRole.ACCOUNTANT` added (migration `20261106020000_staff_tasks`). Added to `FINANCE_VIEWERS` (so it genuinely gets "Accounts, Reports" read access as described) and to the invite/role-change DTOs' assignable-role lists. Deliberately *not* added to `RECORD_WRITERS`/`RECORD_MANAGERS` — those are allow-lists, so simply not including it there already satisfies "only Accounts/Reports/Bills access" for every other module (Goat Farm, Land, Documents, etc.) with zero extra code.
2. **`StaffTask` model**: `title, description?, assignedToUserId, assignedByUserId, priority (LOW/MEDIUM/HIGH), module (GOAT_FARM/DAIRY_FARM/AGRICULTURE/HOUSEHOLD/OTHER — a descriptive tag; none of those modules besides Goat Farm need to exist for this field to be valid data), dueAt, status (PENDING/IN_PROGRESS/DONE), completedAt`. A genuine hard delete is allowed (unlike financial records) — tasks are operational, not audit-critical history — still `@AuditAction`-logged.
3. **Visibility/permissions** (`StaffTasksController`/`StaffTasksService`): OWNER/ADMIN — full CRUD, any task. MANAGER/ACCOUNTANT — view every task, cannot assign/edit/delete (`TASK_FULL_VISIBILITY`/`FINANCE_VIEWERS`-equivalent read scope). STAFF — only their own tasks, may update status forward-only via a dedicated self-service `PATCH .../status` route (checked against both role and `assignedToUserId === callerUserId`, not just one or the other). VIEWER/ACCOUNTANT are explicitly blocked from that status route even if somehow assigned a task — "view only" is enforced literally, not just by UI omission.
4. **Notifications — no new delivery mechanism**: assignment and completion are direct, specific-recipient calls to the existing `NotificationsService.notifyUsers`/`notifyRoles` (assignee on create; OWNER/ADMIN on completion). The automatic "task overdue" warning reuses the existing 10-minute cron (`NotificationRulesService.evaluateWorkspace`, the same engine that already generates health/kidding/lease/approval reminders) via a new `overdueTaskCandidates` method and a `STAFF_TASK` `NotificationCategory`/`CATEGORY_DEFAULTS` entry (owner-configurable recipients, same as every other automatic category) — a once-only alert per task via its existing `dedupeKey` mechanism. Because `STAFF_TASK` notifications land in the same `Notification` table as everything else, the dashboard's existing bell-icon unread badge counts them automatically — no new badge-counting code.
5. **Flutter**: Staff screen gained a `TabBar` (Members / Tasks). Tasks tab: filter (All/Pending/In Progress/Done/Overdue — Overdue is a derived, not-a-real-enum-value filter handled specially server-side), search (title or assignee name), an "Assign task" button gated by `canAssignTasks` (OWNER/ADMIN). Dashboard gained `StaffNotificationsCard` — soonest-due-first list of the caller's visible tasks, red dot (overdue) / yellow dot (due today), tap opens `TaskDetailDialog` with status-advance buttons when the viewer may act on it.
6. **Bug found and fixed in passing**: `notifications_screen.dart`'s recipient-role picker (`_assignableRoles`) listed two roles that have never existed in this schema — `'PAYABLE'`, `'GENERAL'` — and omitted the real `VIEWER`. Fixed to the real role list (now including `ACCOUNTANT`) since it sits directly in this feature's path (configuring who gets `STAFF_TASK` alerts) and was already broken before today.

**Reasoning:** Everything here either reuses an existing mechanism (Notification table, cron rule engine, allow-list RBAC pattern) or is new state a dedicated, well-scoped model needed — no parallel task/notification system was built. The hard-delete choice for tasks (vs. every other model's soft-deactivate) is a deliberate, explicit exception, consistent with this app's treatment of non-financial operational records.

**Status:** Confirmed. Backend `npx tsc --noEmit` clean, 104/104 unit tests pass. Live E2E (`scripts/e2e/staff-tasks.e2e.mjs`, 21/21) covers creation/notification-on-assign/role-scoped visibility/forbidden-assign-by-accountant/forbidden-status-update-by-accountant/cross-tenant-403/forward-only-transitions/notification-on-complete/owner-edit/reassign/filter/search/invalid-assignee/delete. The overdue-cron path was separately verified live (created a past-due task, manually triggered `notification-rules/run`, confirmed the "Task overdue" notification appeared). `flutter analyze` clean, 67/67 Flutter tests pass. Full E2E suite re-run afterward with zero regressions (three scripts needed a one-time edit to the now-renamed seed workspace name, "Chawli Farms" — see D053).

---

## 2026-11-06 — D055: Customers & Suppliers Notifications + Delivery Tracking, and the "Top 3 Businesses" tips CMS

**Context:** A follow-up "super prompt" re-stated everything already built (D052–D054) and asked for 3 more items: (8) Customers & Suppliers notifications including a "Payment Due" concept, plus delivery tracking; (9) an admin-curated "Top 3 Businesses" tips section; (10) full drag-and-drop dashboard customization. Confirmed with the user first (AskUserQuestion): "Payment Due" (money owed by/to a contact with a due date) requires an invoice/bill-with-due-date model that doesn't exist in this system at all (only posted transactions, no outstanding-balance concept) — deferred rather than faked. Item 10 is a large standalone feature (persisted per-user layout, resize, hide/show, mouse-drag on web + long-press-drag on mobile) — sequenced after 8 and 9, which are small and clear, per the user's choice.

**Decision:**
1. **`ContactDelivery` model**: `orderDate, expectedDeliveryDate, status (PENDING/DELIVERED)`. "Late" is a derived display state (`status === PENDING && expectedDeliveryDate < now`) on both backend (cron) and Flutter (`ContactDelivery.isLate`), never a third stored value — same pattern as `StaffTask`'s overdue flag (D054). New `GET/POST .../contacts/:id/deliveries` and `PATCH .../deliveries/:deliveryId` routes, open to any active member (matching the existing Contact write routes, which already have no role restriction beyond workspace membership — consistency, not a new permission tier).
2. **Contact-activity notifications** (new `CONTACT_ACTIVITY` category): "New customer/supplier added" fires from `ContactsService.create` immediately after the row is created; "Payment received" fires from `TransactionsService.recordIncome` only when the transaction's `contactId` resolves to a `CUSTOMER` (never a `SUPPLIER` — asymmetric by design, matching exactly what was asked, not a guessed "payment made" notification that was never requested). Both go through `notifyByRule` (not a hardcoded role list), so the owner-configurable-recipients mechanism (D054) applies here too. The automatic "delivery late" warning reuses the same 10-minute cron as task-overdue/health/lease/approval reminders (`lateDeliveryCandidates`, `dedupeKey` per delivery).
3. **Notification category filter added** (`GET /notifications?category=...`) — a small, backward-compatible addition to `ListNotificationsQueryDto`/`NotificationsService.list`, needed so the dashboard's new Customers & Suppliers card can show only `CONTACT_ACTIVITY` items without over-fetching and filtering client-side.
4. **`FarmingTip` CMS**: `category (GOAT_FARM/DAIRY_FARM/AGRICULTURE), title, body, imageUrl?, readMoreUrl?, isActive`. Admin-entered content only — `imageUrl` is a plain URL string the admin pastes (no new upload pipeline; reusing the Attachment system here would force an authenticated-fetch `Image.memory` pattern for a dashboard card that needs a plain `Image.network`, more complexity for no real benefit). Explicitly **not** a live internet-scraping feature — confirmed with the user in the prior round that "Latest international updates" means admin-curated content, matching the request's own "Admin can Add/Edit/Delete... No Hardcoded Fake Data" line. Scoped per-workspace (not platform-wide) for consistency with every other model in this app; `GET .../top-three` (any member) returns the single newest active tip per category — multiple historical tips per category may exist, only the latest is surfaced, matching "Top 3" literally (3 cards, not an unbounded feed). Management (create/update/delete, full list including inactive) is OWNER/ADMIN-only, exposed as a new "Top 3 Businesses tips" section in Settings.
5. **New dependency**: `url_launcher` (open a tip's "Read More" link in the system browser) — no existing mechanism in this app opens an external URL; a plugin is the only reasonable option, same justification as the earlier `qr_flutter`/`file_picker` additions.
6. **Flutter**: `ContactDetailScreen` (new route `/contacts/:contactId`) — previously no contact detail page existed at all, just a flat list; now shows contact info plus the delivery list with "Mark delivered." `CustomerSupplierNotificationsCard` and `TopBusinessesCard` added to the dashboard. A notification's `link` field (`/contacts/{id}`) now resolves to a real screen via the existing generic `context.go(n.link!)` navigation — no new wiring needed there.

**Reasoning:** Every new notification/cron path reuses the exact mechanisms built for D054 (`notifyByRule`, `notifyUsers`, the cron rule engine, `dedupeKey`) — no second notification system. The asymmetric customer-only "payment received" trigger and the deferred "payment due" both come directly from reading the request literally rather than over-building a symmetric AR/AP system nobody asked for yet.

**Status:** Confirmed. Backend `npx tsc --noEmit` clean, 104/104 unit tests pass (unchanged — no existing test touched this code). Live E2E (`scripts/e2e/contacts-notifications-tips.e2e.mjs`, 20/20) covers contact-creation notifications for both types, payment-received firing only for a customer (not a supplier), delivery creation/list/mark-delivered, the cron-driven "delivery late" warning (verified via a manual `notification-rules/run` trigger), cross-tenant 403, tip creation/role-gating (STAFF 403 on create, can still read `top-three`), newest-tip-per-category selection, deactivate, and delete. Full broader E2E regression pass (`completeness.e2e.mjs`, `staff-tasks.e2e.mjs`) re-run afterward with zero regressions. `flutter analyze` clean, 67/67 Flutter tests pass.

---

## 2026-11-06 — D056: Drag-and-drop dashboard customization — per-user/per-workspace-default layout, 2-column grid, resize, hide/show, role-filtered even after Reset

**Context:** The last of the three items deferred in D055 — the single largest ask so far: every dashboard widget becomes movable (long-press to enter Edit Mode, drag to reorder across a 2-column desktop / 1-column mobile grid, resize, hide/show), saved per user in the backend so the same layout opens after logout/login, with an OWNER-settable workspace default and strict role-based widget visibility that survives Reset.

**Decision:**
1. **Two new tables**, deliberately separate rather than one nullable-FK table: `UserDashboardLayout` (`userId, workspaceId, widgetId, positionOrder, column, size, isVisible`, unique per `[userId, workspaceId, widgetId]`) and `WorkspaceDefaultDashboardLayout` (same shape, scoped to `[workspaceId, widgetId]`, no user). A nullable `userId` on one table would have let Postgres's unique index allow multiple "default" rows per widget (`NULL` is never equal to `NULL` in a unique index) — two real tables sidestep that entirely rather than working around it.
2. **Resolution order** (`DashboardLayoutService.getLayout`): the caller's own saved rows, else the workspace's OWNER-set default, else the app's built-in default (`DASHBOARD_WIDGETS` in `dashboard-widgets.config.ts` — column/order/size the current dashboard already uses, so a user who never touches Edit Mode sees exactly what existed before this feature). `widgetId` is a plain string, deliberately not an enum — adding a ninth widget later should never need a migration. A widget missing from a saved layout (e.g. added to the app after the user last customized) is appended automatically (`fillGaps`), visible, at its built-in position — it never silently disappears.
3. **Role filtering is enforced on every read AND write**, not just at Reset: `allowedWidgetsFor(role)` filters `DASHBOARD_WIDGETS` by each widget's optional `allowedRoles` (today only `financial_report` has one — `['OWNER','ADMIN','MANAGER','ACCOUNTANT']`, matching the existing `canViewFinance` rule). `saveLayout` silently drops any widget a role isn't allowed to have, even if the client sends it — a STAFF member cannot smuggle `financial_report` into their own saved layout by crafting the request directly. Live-verified in E2E.
4. **"Super Admin"/"Admin" mapped to workspace OWNER/ADMIN** (same mapping used throughout D052–D055 — this app has no separate "Super Admin" concept at the workspace level, only the platform-wide `SUPER_ADMIN_OWNER`, which is a different axis entirely). Only OWNER may `PUT .../dashboard-layout/default`; ADMIN/ACCOUNTANT/STAFF may only change their own layout, exactly as specified.
5. **Routes** follow this app's established `/workspaces/:id/...` convention rather than the request's literal `/dashboard/layout` paths (every other endpoint in the system is workspace-scoped for tenant isolation via `WorkspaceGuard`; a bare `/dashboard/layout` would have no natural place to resolve "which workspace, which role" from). `GET/POST .../dashboard-layout`, `POST .../dashboard-layout/reset`, `PUT .../dashboard-layout/default`.
6. **"Full Width"** is handled as its own section rendered above the 2-column grid (every widget with `size: FULL_WIDTH`, ordered among themselves, regardless of their stored `column`) rather than literally spanning both Row children of a 2-column layout — simpler and more robust than a mixed grid/flow layout, and it matches how `financial_report` already looked on the pre-customization dashboard (its own full-width row above Quick Actions). Dragging a Full-Width widget into a column slot demotes it to `MEDIUM` (a column slot and the full-width strip are mutually exclusive); promoting *to* Full Width is a 3-dot-menu action only, not a drag target.
7. **Flutter drag mechanism**: no new package — `Draggable`/`DragTarget` (built into Flutter), not `LongPressDraggable`, for the actual reordering, because entering Edit Mode (via `GestureDetector.onLongPress`, which fires after Flutter's default ~500ms — matching the spec's "500ms" with no custom timer) and dragging-to-reorder are two separate gestures: once in Edit Mode, dragging starts immediately from a dedicated handle icon, not from another long-press. A thin `DragTarget<String>` sits before every widget and once after the last one in each column/section (`_DropGap`) — dropping there reorders via `DashboardLayoutController.moveWidget`/`moveFullWidth`, each of which updates local state immediately (instant visual feedback) and then persists via `saveLayout` ("auto-save on every drag end"). The shake animation is a small looping `Transform.rotate` (±~0.86°) via `AnimatedBuilder`, not a physics simulation — visually the same effect the spec asked for, implemented at a fraction of the complexity.
8. **Mobile (narrow) layout**: both real columns merge into one ordered list for display (`mergedForMobile`), but a drop still resolves to whichever real column the neighboring slot's item belongs to (`_resolveColumn`) — so the 2-column arrangement is preserved and reappears correctly if the window widens again, rather than being destroyed by a phone-width drag.

**Reasoning:** Keeping role-filtering as a pure function applied uniformly to every read/write path (rather than, say, only checking it in the UI) is what makes "never shown even after Reset" actually true server-side, not just a client-side convenience. Separate tables for user-vs-workspace-default avoids a real Postgres unique-index gotcha rather than working around it with application logic. Reusing `Draggable`/`DragTarget` instead of a third-party reorderable-grid package keeps this dependency-free, at the cost of the full-width strip being a separate section instead of a literal grid-cell span — a reasonable trade given the alternative (a custom flow/mixed-grid layout engine) is substantially more code for a cosmetic difference.

**Status:** Confirmed. Backend `npx tsc --noEmit` clean, 104/104 unit tests pass. Live E2E (`scripts/e2e/dashboard-layout.e2e.mjs`, 16/16, run twice to confirm determinism — each run creates its own throwaway workspace specifically so one run's "set workspace default" can never pollute the next run's "reset falls back to the built-in default" assertion) covers: built-in default for a brand-new user, role-based widget exclusion (STAFF never receives `financial_report`, including when attempting to sneak it into a save request), save/reorder/hide/resize, persistence across a fresh login, Reset, OWNER-only workspace-default (403 for STAFF), a new member inheriting the workspace default, cross-tenant 403, and invalid-widget-id rejection. `flutter analyze` clean, 75/75 Flutter tests pass (8 new, covering the pure reordering/resize/hide/reset logic in `DashboardLayoutController` with a fake repository — `dashboard_layout_controller_test.dart`). The actual drag gesture, shake animation, and toolbar are implemented per the spec but not mechanically testable by `flutter test` (no real pointer/touch simulation in this harness) — manual verification in a live browser is still pending.

---

## 2026-11-07 — D057: Drag-and-drop dashboard customization (D056) removed per user feedback on its UI/UX

**Context:** After seeing D056's Edit Mode (shake animation, drag handles, 3-dot menus, toolbar) live, the user said its UI/UX was bad and asked for it to be removed, with the dashboard going back to the fixed layout from the earlier prompts (D052/D055).

**Decision:** Full removal, not a disabled/hidden feature: deleted the Flutter side (`core/dashboard_layout/` entirely, `dashboard_layout_grid.dart`, `dashboard_layout_controller_test.dart`) and the backend side (`modules/dashboard-layout/`, its E2E script), dropped `UserDashboardLayout`/`WorkspaceDefaultDashboardLayout`/`DashboardWidgetSize` via a new down-migration (`20261107000000_remove_dashboard_layout`), and removed the module registration from `app.module.ts`. `DashboardScreen` reverted to a fixed, non-editable layout: KPI row, Financial Report + Quick Actions side by side (unchanged since before D056), then a fixed two-column pairing of Notifications/Recent Transactions/Goat Farm/Staff Notifications/Customers & Suppliers Notifications/Top 3 Businesses — the same widget set D055 asked for, just not movable.

**Reasoning:** Per this project's own convention (delete code that's certain to be unused rather than leave it disabled), keeping the backend API and Flutter controller around with no UI consumer would be dead weight carrying real maintenance cost (a migration, a module, RBAC rules) for a feature the user explicitly rejected. Dropping the tables via a proper down-migration rather than leaving them orphaned in the schema keeps the database consistent with the code.

**Status:** Confirmed. Backend `npx tsc --noEmit` clean, 104/104 unit tests pass (unchanged). `flutter analyze` clean, 67/67 Flutter tests pass (back to the pre-D056 count — the 8 dashboard-layout-controller tests were deleted along with the feature they tested). Live E2E re-run (`completeness.e2e.mjs`, `staff-tasks.e2e.mjs`) with zero regressions. Rebuilt and redeployed via the desktop launcher.

---

## 2026-11-07 — D058: Drag-and-drop dashboard restored and expanded; new Dairy, Crops, Inventory, and Weather modules; dashboard visually redesigned; workspace renamed "Chawli Smart Farms"

**Context:** The user supplied a reference dashboard image ("Abaid Goat Farm Dashboard.png") with a "SUPER PROMPT" asking for a close visual replication, while simultaneously saying not to touch drag-and-drop — directly contradicting their own immediately-prior instruction (D057) to remove it. The reference image also showed several features the app doesn't have (Crops/Agriculture, Weather, Milk Record, Inventory). Rather than guess, three clarifying questions were asked: (1) drag-and-drop stays removed or is rebuilt — user said rebuild it; (2) workspace display name — user said "Chawli Smart Farms" (a third option, not either offered); (3) whether to build the missing features for real or skip them — user said build them for real, following the picture, and to include weather/temperature charts and goat photos using real data only.

**Decision:**
- **Drag-and-drop restored**, functionally identical to D056 (long-press to enter Edit Mode, `Draggable`/`DragTarget` reordering, resize, hide/show, OWNER-settable workspace default, role-filtered even after Reset) — same backend tables (`UserDashboardLayout`, `WorkspaceDefaultDashboardLayout`, `DashboardWidgetSize`) recreated via a fresh migration (`20261107010000_dashboard_dairy_crops_inventory_weather`), same `modules/dashboard-layout/` backend module, same `core/dashboard_layout/` Flutter package — plus 4 new widget ids (`top_expenses`, `agriculture`, `milk_record`, `inventory`) added to the shared widget registry so the new modules below appear as draggable dashboard cards, not just standalone screens.
- **Four new real, tested modules**, each with full CRUD, role gating, audit actions, and a dashboard card wired to live backend data:
  - **Milk Records** (`MilkRecord`): per-animal dairy log with a summary (total liters, average/day) over a configurable window.
  - **Crops** (`Crop`): optionally tied to a `LandParcel`, status lifecycle (PLANTED → GROWING → HARVESTED/FAILED), yield recorded on harvest, a "currently growing" summary.
  - **Inventory** (`InventoryItem`): quantity + low-stock threshold per item, a dedicated low-stock view, a new `/inventory` screen (previously built but hidden from the main menu — now promoted into it, see below).
  - **Weather**: workspace-level settable location (OWNER/ADMIN only), live current conditions + 4-day forecast via **Open-Meteo** (free, no API key) — chosen specifically because fabricating weather numbers would violate this project's no-mock-data rule; a genuinely live, real external data source was the only way to honor both "include weather" and "no dummy data."
- **Dashboard visually redesigned**: a gradient hero banner (workspace name, "Goat & Agriculture Manager" subtitle, tagline) replacing the plain title bar, and a top KPI row (Total Goats, Crops Growing, and — only for roles that can view financial reports — Total Income/Total Expenses) matching the reference image's top section, feeding into the same (now-restored) drag-and-drop grid below it.
- **Sidebar updated**: `/land` (Land Records) and `/inventory` promoted from `hiddenFromMainMenu` into the visible `sidebarNavItems`, since both are now substantial, reference-image-visible features with their own screens; `/household-accounts`, `/records`, and `/ai-assistant` remain reachable but off the main menu (no change to that part of D052's menu-trim decision, which this request didn't revisit).
- **Workspace renamed** to "Chawli Smart Farms" per the user's explicit choice (superseding the earlier "Chawli Farms" rename).
- Deliberately **not** built: decorative stock photography, a literal "Upgrade to Pro" card, and a Household/dairy-farm-wide rebrand — none of these are real functional features, and the no-dummy-data/no-placeholder rule rules out faking them.

**Reasoning:** The later, explicit answers ("rebuild drag-and-drop," "build the missing features for real," "Chawli Smart Farms") take precedence over the contradictory "do not touch drag-and-drop" line in the pasted prompt, since they were given directly in response to a clarifying question about that exact contradiction. Weather specifically required sourcing real external data rather than skipping the feature or faking it, to satisfy both the image-fidelity ask and the project's standing data-integrity rule simultaneously.

**Status:** Confirmed. Backend `npx tsc --noEmit` clean, 104/104 unit tests pass. Combined live E2E (`scripts/e2e/dashboard-dairy-crops-inventory-weather.e2e.mjs`, 36/36) covers: dashboard-layout default/role-filtering/save/reset/OWNER-only-default, milk create/list/summary/RECORD_MANAGERS-gated delete, crops create-with-parcel/invalid-parcel-400/status-filter/summary/harvest-with-yield/RECORD_MANAGERS-gated delete, inventory create/low-stock/restock/RECORD_WRITERS-gated create, weather 404-before-location/real geocode+forecast/OWNER-only location-set/403-for-STAFF/unrecognized-location-400/clear-location, and cross-tenant 403 for all three new modules. Full regression pass across all other E2E scripts (`ai-drafts`, `animal-photo`, `backup`, `completeness`, `contacts-notifications-tips`, `farm`, `land-documents`, `reports-sync`, `security-qa`, `staff-tasks`, `whatsapp`, `workspace-members`) — zero regressions (the SMTP-dependent checks in `notifications.e2e.mjs` were skipped as expected: that script requires the backend to be started with `SMTP_HOST` pointed at its local test sink, which this instance wasn't — unrelated to this work). `flutter analyze` clean, 67/67 Flutter tests pass. Rebuilt and redeployed (`flutter build web --release`, backend `npm run build`) via the desktop launcher's server processes.

---

## 2026-11-07 — D059: Dashboard visual fidelity pass — hero illustration, bilingual top-bar language toggle, real-workspace branding, full Crops screen, bottom summary row

**Context:** After D058 shipped the new modules functionally, the user compared the live result against the reference image again and said it still looked like the old, plain dashboard — correctly: D058 wired up real data but left the actual visual presentation (hero banner, KPI cards, cards' internal styling) largely as it was before, closing the functional gap but not the visual one the reference image asked for. Separately, the user asked for login credentials to check it themselves, which surfaced that the running Chrome window was serving a stale cached build from before D058's rebuild (Flutter web's service worker caches the previous `main.dart.js` across reloads of an already-open tab) — fixed by opening a fresh incognito window each time a new build is deployed, which bypasses the cached service worker entirely.

**Decision:**
- **`FarmIllustration`** (`core/widgets/farm_illustration.dart`): a small vector farm scene (gradient sky, hill, sun, goat/crop icons) built from plain Flutter primitives — no external/stock photography (none was available to source safely and license-free in this environment) but genuinely decorative, not data. Used in the dashboard hero banner and the Goat Farm card's thumbnail panel.
- **Hero banner redesigned**: now includes the illustration, and two functional pill buttons ("Goat Farm" → `/goat-farm`, "Agriculture" → `/crops`, the new Crops screen below), matching the reference's quick-nav pills under the title.
- **KPI cards** gained an optional real-data subtitle line; Total Goats now shows "Healthy: N · Attention: N" from the same farm-overview data already used elsewhere.
- **Financial Report chart**: the Profit line (previously hidden on the dashboard, shown only on Reports) is now shown alongside Income/Expenses with a 3-item legend, matching the reference's 3-line chart — `MonthlyTrendChart`'s existing `showNet` flag just needed flipping back on.
- **Weather card**: added a one-line farming tagline computed from the real forecast (`Good weather for farming` / a rain or heat warning) — never fabricated advice, a plain read of the same condition/temperature already on screen.
- **Goat Farm card**: added the illustration thumbnail alongside the existing real stat grid (Total/Healthy/Attention/Pregnant).
- **New `/crops` screen** (`features/crops/presentation/crops_screen.dart`): the Crops module had real backend CRUD since D058 but no standalone UI (only a dashboard widget) — the reference image's "Crops" sidebar entry needed one. List with status filter chips, add dialog (name, area + unit, optional land parcel), mark-harvested dialog (yield + unit), delete. Added to the sidebar's main menu and the router.
- **Top bar**: added a real, functional EN/اردو language-toggle pill (same `localeProvider` Settings already used, just reachable without leaving the screen) and fixed the profile menu's role line, which was showing the platform-level `globalRole` ("USER") instead of the signed-in member's actual workspace role ("Owner") — now reads `workspace.myRole`, title-cased, falling back to the platform role only when no workspace is selected.
- **Sidebar branding**: the header previously showed a hardcoded "Tangent Smart Manager" (a leftover product name from before this app was built out) regardless of which workspace was open; it's now `ConsumerWidget` and shows the real, current workspace name, with a gradient goat-icon mark in place of the old generic graph icon.
- **`BottomSummaryRow`** (`features/dashboard/presentation/widgets/bottom_summary_row.dart`): a row of real-data quick-link tiles below the main widget grid (Bank & Accounts balance, Land plot count, Milk Record average/day, Inventory) — the reference image's bottom summary-card row, scoped to modules that actually exist. No "Sell/Buy" tile (no such feature anywhere in the app) and no separate "Recent Activity" tile (the `recent_transactions` dashboard widget already covers that) — added rather than faked.
- Still deliberately not built: real photographic goat/farm imagery (no safe, licensed source available), a date-range picker on the hero banner, a bottom mobile tab bar, and the "Upgrade to Pro" card (not a real feature — this is a single-tenant, non-subscription deployment).

**Reasoning:** The gap the user was reacting to was specifically visual polish, not missing functionality — D058 already had the right data and screens behind most of what's visible here. The fix was almost entirely presentational (illustration, chart line, subtitle, pill buttons, a renamed getter) plus the one genuinely missing piece, a standalone Crops screen, which the reference image clearly called for and the backend already fully supported.

**Status:** Confirmed. `flutter analyze` clean, 67/67 Flutter tests pass (unchanged — this pass touched presentation only, no controller/model logic). Backend unchanged, `npx tsc --noEmit` re-confirmed clean. Rebuilt (`flutter build web --release`) and redeployed; verified the static web server is serving the freshly built `main.dart.js` (file timestamp checked against build time). Visual confirmation requires opening a **fresh/incognito** browser window rather than reusing an already-open tab, because Flutter web's service worker otherwise serves the previous build's cached JS even after the server has the new files — documented here since it bit this exact deploy once already.

---

## 2026-12-02 — D060: Permanent cache fix + full-project feature audit + Milk Records screen (the missing add-UI)

**Context:** The repeated "nothing changed" reports turned out to have two real, separate causes, found and fixed in this pass: (1) `flutter build web` registers a service worker by default, which keeps serving a previously-cached `main.dart.js` to any browser tab/profile that had visited before, even after the server has a newer build and even after an in-place reload — only a brand-new, never-before-visited browser profile (e.g. a fresh Incognito window) was guaranteed to see a new build; (2) the user was then asked to do a full project audit ("poory project ka jaiza lo") — every feature, grouped into built-and-visible, built-but-not-properly-usable, and not-built-at-all.

**Decision — cache fix:** `flutter build web` is now run with `--pwa-strategy=none`, which stops the generated `flutter_bootstrap.js` from calling `navigator.serviceWorker.register(...)` at all. New visits never install a service worker, so this exact failure mode cannot recur for anyone who hasn't already got the old one installed (an already-affected browser profile still needs one manual site-data clear to remove the pre-existing worker, same as before).

**Decision — audit findings (the "built but not correct" list):**
- **Milk Records** — full backend CRUD existed (create/list/summary/delete) but **no UI anywhere could create a record**: the dashboard card was read-only, and the bottom-summary tile linked to `/goat-farm`, which has no milk UI either. Fixed: a new `/milk-records` screen (`features/milk_records/presentation/milk_records_screen.dart`) — summary strip (total/average/count), per-animal filter chips, add dialog (animal dropdown from the real herd, date picker, quantity, notes), delete — added to the main sidebar menu. The dashboard card's "View All" and the bottom-summary tile now both point here instead of `/goat-farm`.
- **FEATURES.md corrections** — two stale lines fixed: the workspace list was marked "no switcher UI yet" though `WorkspaceSwitcher` has existed in the top bar since earlier work; the Dashboard section's sidebar description predated this session's sidebar expansion (Crops/My Records/AI Assistant/Help/About were missing from the written list, not from the app).
- **Confirmed working as designed, not bugs**: WhatsApp linking, Backup, and Farming Tips management are real and functional but live as sections inside Settings rather than as standalone sidebar pages — intentional grouping, not brokenness. Weather has no standalone screen, only the dashboard widget's inline current-conditions/forecast/set-location — complete for what it does, just minimal.
- **Confirmed genuinely not built**: "Household Accounts" is a sidebar entry with **no backend module behind it at all** (only an incidental text mention in the AI extraction prompt) — it resolves to the honest `ModulePlaceholderScreen` ("not built yet"), which is working as intended (no dead-link fakery) but the feature itself does not exist.

**Reasoning:** Both problems had been mis-diagnosed repeatedly as "the same broken design" when they were actually two distinct, fixable things: a caching mechanism outside the app's own control, and one real functional gap (Milk Records) that the earlier D058 pass had missed because its backend completeness was verified by E2E script, not by trying to use it as an end user would.

**Status:** Confirmed end-to-end with a real browser automation pass (Playwright + Chrome, driving the actual running app, not just unit tests): logged in, opened `/milk-records`, added a real record via the UI (animal picked from the live herd, quantity `3.25`), confirmed the summary strip and list updated immediately, then deleted it via the same screen to leave no test clutter in the workspace. `flutter analyze` clean, 67/67 Flutter tests pass. Rebuilt and redeployed.

---

## 2026-12-02 — D061: Household Accounts — built for real (first of a 9-item list; items 2–9 explicitly deferred)

**Context:** The user asked for all 9 "not built" items from D060's audit, in a stated order, with Household Accounts first and "most important." Given the remaining 8 items each carry either a real architecture decision, an external service dependency (OCR, cloud storage OAuth, push notification infra, maps, speech-to-text), or enough surface area to need their own verified pass, building all 9 in one unverified sweep would repeat the exact mistake D060 just finished diagnosing — a backend that technically exists but was never actually driven as a user would. This entry covers item 1 only, built completely and verified; the reasoning for stopping there is in its own section below.

**Decision — architecture:** Household Accounts reuses the existing centralized double-entry ledger (`LedgerService.postEntry`/`reverseEntry`) instead of a second bookkeeping system, matching CLAUDE.md §3 and ACCOUNTING.md's standing rule ("every financial record posts through this, never a parallel ledger"). Two minimal additions make this possible:
- `Account.isHousehold` and `JournalEntry.isHousehold` (both `Boolean @default(false)`) — a Household entry can only reference Household-flagged accounts (enforced in `HouseholdService`, `BadRequestException` otherwise), keeping the two books visually and functionally separate while sharing one engine, one Money/Decimal type, one audit trail, one approval/reversal mechanism.
- A lazily-seeded default Household chart of accounts (`H-1000` Household Cash, `H-1010` Household Bank, two income categories, six expense categories) — seeded the first time `GET .../household/accounts` is called for a workspace, same pattern as the farm's own `AccountsService.seedDefaultChartOfAccounts`.
- New `HouseholdModule` (`modules/household/`): `recordIncome`/`recordExpense` (thin wrappers around the same `postEntry` the farm's `TransactionsService` uses), `findAll`, `summary(days)` (real totals from `JournalLine` sums, no trend bucketing yet — kept simple for v1), `reverse` (posted entries are immutable per CLAUDE.md — there is no delete, only a reversal, same as every other module). All routes `OWNER`/`ADMIN`-only: this is the household's private money, not farm-operations data for STAFF.
- Flutter: `core/household/household.dart` + `features/household/presentation/household_screen.dart` — summary strip (Income/Expenses/Net, Net as the one emphasized focal figure per the ui-ux-master checklist), Income/Expense dialogs (cash-account + category dropdowns, both scoped to Household accounts only), entry list with a reverse action, real empty/loading/error states. Sidebar: "Household Accounts" moved out of `hiddenFromMainMenu` (where it pointed at the dead `ModulePlaceholderScreen`) into the main menu, now pointing at `/household`. A dashboard tile (`BottomSummaryRow`, OWNER/ADMIN only) links to it with a live net figure.

**Reasoning — why items 2–9 were not attempted in this pass:** Per CLAUDE.md §5 ("work phase by phase, complete each phase before moving to the next") and the user's own instruction to report "kya ban gaya, kya reh gaya aur kyun" (what's done, what's left and why), finishing one item properly — with a real migration, real role gating, real E2E coverage, and a real Playwright-driven screenshot pass at both desktop and phone width — was judged more valuable than touching all 9 shallowly. Several of the remaining items are not primarily coding tasks: Cloud Backup (Google Drive/OneDrive/S3) and Push Notifications need the user's own developer accounts/credentials for those services; Maps needs a choice of provider and an API key; OCR and Voice-to-Record need a decision on which speech/vision service (or an on-device model) to integrate; Feature Flags/Client Licensing need a decision on what a "license" means for a single-tenant deployment. These are flagged, not silently skipped.

**Status:** Confirmed. Backend: new migration `20261202000000_household_accounts` applied; `npx tsc --noEmit` clean; 104/104 existing unit tests still pass (unchanged — no existing logic was touched beyond the two new optional boolean fields and `LedgerService`'s two call sites). New live E2E `scripts/e2e/household.e2e.mjs`, 12/12 passing: accounts auto-seed, role gating (STAFF 403 on every route), record income/expense, cross-book rejection (posting a Household entry against a farm account → 400), list, summary totals, reversal, summary reflecting the reversal, cross-tenant 403. Flutter: `flutter analyze` clean, 67/67 tests pass. Verified with a real Playwright + Chrome pass against the running app (not just unit tests): logged in, opened `/household` at both 1400px and 390px width, confirmed no clipping/overlap in the header at phone width (a real bug found and fixed in this pass — the two-button header wrapped the title letter-by-letter below 560px; fixed with a width-based `LayoutBuilder` that stacks the title above the buttons on narrow screens), recorded a real ₨75,000 income entry end-to-end and watched the summary update, reversed it afterward (immutable-ledger rule — no delete), and checked the screen under the Urdu locale toggle for RTL layout correctness (sidebar and nav mirror correctly; this screen's own body copy is still English-only, consistent with the already-documented scope boundary in DECISIONS.md D014 — not a regression introduced here).

---

## 2026-12-02 — D062: Items 2–6 (Forgot/Reset Password, Invoices, Feed Inventory + Health templates, Feature Flags, Saved Reports)

**Context:** Direct continuation of D061's list, per the user's explicit decisions for each open question (no-email-service admin-generated reset code; simple on/off-only feature flags, no licensing/payment; Feed as an Inventory category rather than a new module; scheduled reports deliberately deferred). Maps/OCR/Voice-to-Record/Push Notifications/Cloud Backup/Voice Notes remain deliberately not started — all explicitly require an external service or API key the user hasn't provided yet, and the user confirmed this is fine for now.

**Decision — Item 2, Forgot/Reset Password + Change Email/Password:**
- New `PasswordResetCode` model (hashed code, 1-hour expiry, never stored in plaintext — same pattern as `RefreshToken`). `PasswordResetService` (new, in the auth module): `requestReset` (always resolves the same way regardless of whether the email exists — no account-enumeration leak; emails the code if `MailerService.isConfigured`, otherwise just logs that an admin should generate one), `adminGenerateCode` (Super Admin Owner + MFA, returns the plaintext code once to read out to the user), `resetPassword` (validates the code, updates the password, revokes every other session as a precaution since a code is a weaker proof than the full password), `changePassword`/`changeEmail` (both require the current password as proof; change-password does not force a logout, since proving the current password is already sufficient).
- New routes: `POST /auth/forgot-password`, `/auth/reset-password` (both `@Public()`), `/auth/change-password`, `/auth/change-email` (authenticated); `POST /admin/users/:userId/password-reset-code` (Super Admin Owner + MFA).
- Flutter: a new `/forgot-password` screen (2-step: request code, then enter code + new password — explicitly tells the user to ask an admin for the code since this deployment has no email service), a "Forgot password?" link on the login screen, "Change password"/"Change email" buttons on the Settings Account card, and a "Generate password reset code" action per user in the Admin Console's Users tab (shows the plaintext code once, to read out to the user).

**Decision — Item 3, Invoices (proper document type):**
- New `Invoice`/`InvoiceItem` models — a document layer on top of the existing ledger, never a parallel one: issuing an invoice posts a real `JournalEntry` (`entryType: INVOICE`, Dr Accounts Receivable / Cr the chosen income account) through the same `LedgerService.postEntry` every other module uses. A DRAFT has no journal entry yet; `mark-paid` posts a second real entry (Dr Cash/Bank / Cr Accounts Receivable) and is the only way an invoice's receivable actually clears.
- `Money` gained a `multiply()` method (quantity × unit price) — the one calculation this platform hadn't needed before; covered by a new unit test alongside the rest of `money.spec.ts`.
- A simple, clean A4 PDF (`invoice-pdf.ts`, built directly on `pdfkit`, already a dependency): farm/workspace name, invoice number, dates, bill-to, an itemized table, the total. English only — this deployment has no embedded Urdu/Nastaliq font for `pdfkit`, and Urdu script needs contextual letter-shaping pdfkit doesn't do on its own, so attempting it would render broken, disconnected glyphs; this is the same documented limitation the existing reports PDF exporter already carries (`analytics/exporters/pdf.exporter.ts`), not a new gap.
- Flutter: a new `/invoices` screen (status filter, create dialog with dynamic item rows, issue/mark-paid/download-PDF/delete-draft actions) added to the main sidebar menu, next to Bank & Accounts.

**Decision — Item 4, Goat Farm "Feed Inventory" + Health/Breeding templates — explicitly reusing, not duplicating:**
- No new backend module, per the user's explicit instruction. The existing Inventory module's free-text `category` field already supports "Feed" today; the Inventory screen gained a real category filter (chips, built from whatever categories actually exist) and the add-item dialog gained one-tap "Feed / Medicine / Supplies / Equipment" presets. Low-stock alerting already applied to every category generically — a Feed item at or below its threshold already triggered it with zero extra code.
- Health record "templates": 4 ready presets (CDT Vaccination, Deworming, Routine Checkup, Hoof Trimming) on the existing Add Health Record dialog — tapping one fills type/description/medicine/next-due, still fully editable afterward. Breeding was deliberately left alone: `BreedingMethod` only has two real values (Natural / Artificial Insemination), already a plain dropdown — inventing "3–4 templates" for a 2-value field would be decoration, not a real feature.

**Decision — Item 5, Feature Flags (simple on/off, no licensing):**
- New `FeatureFlag` model (`workspaceId`, `key`, `enabled`) and a small `FeatureFlagsModule` shared by two controllers: `AdminController` (Super Admin Owner + MFA to toggle) and a new `FeatureFlagsController` (any workspace member, read-only — `GET /workspaces/:id/feature-flags`, drives the app's own UI). Six real flags, matching real sidebar modules: `crops`, `inventory`, `milk_records`, `household_accounts`, `ai_assistant`, `weather`. Lazily seeded at `enabled: true` per workspace on first read, so an existing workspace is never missing a row for a flag added later and nothing breaks for anyone who never touches this screen.
- Genuinely wired, not cosmetic: `sidebarNavItems` gained an optional `featureFlag` key and the sidebar filters by it; `app_router.dart`'s redirect logic also blocks direct navigation to a disabled route (not just hiding the link) once the flags have loaded. `weather` is flagged in the data model but not yet wired to hide the dashboard widget — the widget registry doesn't currently thread workspace-level config to individual cards, and wiring it was judged lower value than the five real screens; noted here rather than silently left as dead configuration.

**Decision — Item 6, Saved Reports:**
- New `SavedReport` model (`name`, `reportType`, `params` as JSON) and a tiny `SavedReportsModule`. Deliberately stores no figures — only the report type and the query params that were on screen — so opening a saved report re-runs the real, already role-gated `/analytics/:report` endpoint and can never show stale or drifted numbers. Scheduled reports (auto-run daily/weekly/monthly) explicitly not built — the user agreed this needs a background job system and can wait.

**Reasoning:** Every new module reuses the existing double-entry ledger, role-group constants, `WorkspaceGuard`/`RolesGuard`/`MfaRequiredGuard`, `FormDialog`, and theme — no second system was introduced anywhere (my-starter-kit RULES.md Rule 5). Feature Flags and Saved Reports were both designed to store the minimum possible state (a boolean; a name + params) specifically so they can never drift from the real, live data they point at.

**Status:** Confirmed. Backend: migration `20261202010000_password_reset_invoices_flags_saved_reports` applied; `npx tsc --noEmit` clean; 105/105 unit tests pass (104 existing + 1 new `Money.multiply` test). New live E2E `scripts/e2e/password-reset-invoices-flags-reports.e2e.mjs`, 36/36 passing on a from-scratch backend restart: full forgot/reset/change-password/change-email flow including wrong-password and wrong-code rejections and used-code rejection; feature-flag auto-seed, member read, Super Admin toggle, non-admin 403, unknown-key 400; invoice create/list/issue (posts a real ledger entry)/double-issue rejection/PDF download (verified as a real `%PDF`-prefixed binary)/mark-paid/cash-statement reflecting the payment/draft-delete/issued-delete rejection/cross-tenant 403; saved-report create/list/re-run-the-real-report/delete. Regression: `security-qa.e2e.mjs` re-run clean (60/60) after the Admin/Auth module changes. Flutter: `flutter analyze` clean, 67/67 tests pass. Verified with a real Playwright + Chrome pass against the running app: confirmed "Invoices" now appears in the sidebar; opened `/invoices` (empty state, then the create dialog with its dynamic item rows); opened `/forgot-password` logged out; opened Settings and confirmed the "Change password"/"Change email" buttons render. The Admin Console's new Feature Flags dialog and reset-code button were verified via the E2E suite (36/36, including the Super Admin MFA flow) but not via a live screenshot in this pass — the test Super Admin account isn't a member of any workspace, so the app sends it to "Create workspace" before `/admin` can render; this is pre-existing account setup, not a defect in this work.

---

## 2026-12-02 — D063: Maps, free on-device OCR, free voice input/notes, free local reminders, manual cloud backup, Weather feature-flag wiring

**Context:** The remaining items from D061/D062's deferred list, now unblocked by the user's explicit decisions: OpenStreetMap instead of Google Maps (no API key available), free/on-device engines instead of any paid OCR or speech service, local-only notifications instead of Firebase/APNs (no account set up yet), and a manual download/share flow instead of a direct Google Drive/OneDrive/S3 login (no OAuth credentials yet). Also closes two small gaps D062 explicitly flagged as open: the Weather dashboard widget wasn't yet wired to its feature flag, and Saved Reports had a backend but no sidebar screen (the screen was in fact built in the same work session as D062 but is re-verified here as part of this batch's full regression pass).

**Decision — Item 1, Maps (Land module):** `flutter_map` + `latlong2` (OpenStreetMap tiles, `https://tile.openstreetmap.org/{z}/{x}/{y}.png`, no API key, per the user's explicit instruction never to use Google Maps). `LandParcel` gained optional `latitude`/`longitude` (`Decimal(9,6)`, same D046 re-`.toFixed(6)` pattern as every other Decimal field this project returns). The parcel detail screen shows a live map with a pin when set; `SetParcelLocationDialog` offers both ways the user asked for — tap-to-drop-pin on an interactive map, and typing latitude/longitude directly — converging on the same `PATCH .../land/:id` call. A real phone-width (390px) bug was found and fixed during verification: the dialog's lat/lng fields clipped their last digit in a `Row` at narrow widths; fixed with a `LayoutBuilder` that stacks the fields and swaps the icon-only "apply" button for a full-width labeled one under 360px, matching the project's established narrow-width pattern.

**Decision — Item 2, OCR (Documents module) — free, on-device, honest about platform limits:** `google_mlkit_text_recognition` (free, bundled with the app, no network call, no paid API) for Android/iOS, where it has an engine. It has no Web/Windows/macOS/Linux engine — rather than fake a result or silently do nothing on those platforms, `core/ocr/ocr_service.dart` exposes `ocrSupported` (same `kIsWeb`/`defaultTargetPlatform` pattern as the existing `devicePlatform()` helper) and the new "Scan document" dialog (`scan_document_dialog.dart`) shows the real platform limitation as plain text and still lets the user type the text by hand — the save path is identical either way, so a scanned photo is never a second-class citizen depending on platform. Confirmed the package compiles cleanly into the Web build (`flutter build web` succeeds with it in the dependency graph) even though its recognizer throws `UnsupportedError` at runtime there — this was verified empirically rather than assumed, since a federated plugin's Dart-side API can legally compile for a platform it has no engine for.
- Backend: `Attachment` gained an optional `extractedText` column — the one place recognized/typed text is actually stored, alongside the photo. It's folded into the existing title/filename search (`GET .../attachments?search=`), so a scanned receipt becomes findable by its contents, not just its filename. A "View extracted text" action was added to every attachment tile that has one.

**Decision — Item 3, Voice-to-Record + Voice Notes — free, on-device/browser STT, no paid speech API:** `speech_to_text` (unlike OCR, this package genuinely covers all five platforms the project ships for — Android, iOS, Web via the browser's own Web Speech API, Windows, macOS — confirmed from its own `pubspec.yaml` plugin declarations before relying on it). A single reusable `VoiceInputButton` (`core/voice/voice_input_button.dart`) wraps init/listen/stop/error state once; every caller just gets a transcript via a callback.
  - **Voice-to-Record**: a mic icon inside the AI Assistant's existing free-text field. Speaking fills the exact same text the user would otherwise type, which still goes through the existing, unchanged `draftFromText` → human-review → approve pipeline — voice is a new *input method*, not a new, unreviewed write path (CLAUDE.md §3: AI-derived data never posts without approval).
  - **Voice Notes**: a new "Voice note" action in Documents (both the general library and any record's Photos & Documents card) opens a dialog with the same mic button plus an editable text field; saving uploads the transcript as a small `.txt` attachment with `extractedText` set to the same content — reusing the OCR item's storage/search/view-text plumbing rather than inventing a second one.
  - **Backend, a deliberate, reviewed change**: `Attachment` uploads previously accepted only JPEG/PNG/WEBP/PDF by magic-byte sniffing; a voice note's transcript is a plain-text file, so `sniffMimeType` gained a `text/plain` branch (`looksLikePlainText`: valid UTF-8, no embedded control/null bytes). This is safe by construction, not just by convention: `DocumentsController.download` already fixes `Content-Type` to the sniffed value and always sends `X-Content-Type-Options: nosniff`, so even adversarial-looking text (e.g. a transcript that happens to contain `<script>`) is served inertly and can never be interpreted as HTML/SVG by a browser. The pre-existing "SVG script-carrier rejected" test was deliberately changed to its new, correct expectation (accepted as inert `text/plain`, never as `image/svg+xml`) rather than left failing — the security property it protected (never execute uploaded content) still holds, proven by a new assertion that checks the actual served `Content-Type` + `nosniff` header, not just the upload's status code.
  - One real bug found and fixed during verification: the first version of `VoiceInputButton` let an exception from the browser's speech API (e.g. permission denied, no microphone) escape uncaught, visible as an "UNCAUGHT: Error" in the browser console even though the UI kept working. Every plugin call in the button and in `showTestNotification` (see Item 4) is now wrapped so a failure degrades to "couldn't do that, type instead" rather than an unhandled exception.

**Decision — Item 4, Push Notifications — free local notifications, no Firebase/APNs account:** `flutter_local_notifications` (covers Android, iOS, macOS, Linux, Windows *and* Web via their own respective free OS/browser notification APIs — confirmed from its plugin declarations, so no platform is left behind). `core/reminders/local_reminders_service.dart` wraps init/permission/schedule/cancel, every call defensively caught so a denied permission or unsupported browser never crashes the app. Reminders are derived entirely from data the app already has — nothing new invented:
  - Vaccine/health due dates and upcoming kidding dates, from the existing `FarmOverview.dueHealth`/`upcomingKiddings` (already computed for the Goat Farm screen).
  - Low-stock items, from the existing `lowStockProvider`.
  - A daily "feeding time" reminder — the one category with no existing backend concept to read from; rather than invent a fake "feeding schedule" entity, this is a plain user-configurable daily local reminder (default 7:00 AM, changeable in Settings) — honest about being a simple timer, not pretending to track actual feeding events.
  - A documented, honest limitation: a local notification is only as fresh as the last time the app scheduled it (`remindersSyncProvider`, run once per app session from `AppShell`) — there is no server push to wake a closed app or tab. On Web specifically, a scheduled reminder can only fire while that tab stays open. Settings' new "Reminders" section states this plainly rather than implying always-on delivery it can't provide without a server (which the user said not to build yet).
  - Settings gained the requested ON/OFF toggle plus a "Send a test notification" button so the user can confirm their device/browser actually allows notifications before relying on a scheduled one days away.

**Decision — Item 5, Cloud Backup — manual download/share, no Drive/OneDrive/S3 login:** The existing Backup module already created encrypted server-side backups and could download one's bytes buried in a per-item menu; nothing was duplicated. Added `share_plus` (covers all five platforms; on Web it automatically falls back to a plain file download when no native share target exists, so the one code path does the right thing everywhere). A new, prominent "Download / share latest backup" button sits next to "Back up now", and "Share (Drive, WhatsApp, email…)" was added beside the existing "Download" in every backup's action menu — one tap opens the OS share sheet (or downloads the file on Web/desktop), so the user can hand it to Drive, WhatsApp or email themselves, exactly as asked. The section's copy now states plainly: *"Manual Cloud Backup: there is no direct Google Drive/OneDrive login yet — download or share the backup file yourself."*

**Decision — Item 6, two closing gaps:**
- **Weather feature flag** was defined in the data model (D062) but not wired to the dashboard; `dashboard_layout_grid.dart` now filters the widget list by `isFeatureEnabled(ref, 'weather')` (and the other three widget-to-flag mappings already wired) before rendering, so turning the flag off in Admin → Feature Flags makes the Weather card disappear from the dashboard entirely, confirmed live (see Status).
- **Saved Reports screen** — confirmed, with a fresh live run in this session, that the screen (sidebar entry, list, save/open/delete) that was in fact already built alongside D062's backend is complete and working; no further code was needed, only re-verification as part of this batch.

**Reasoning:** Every new package was checked against its own declared platform support (`pubspec.yaml`'s `flutter.plugin.platforms` block) before being relied on, rather than assumed — this caught that `speech_to_text` and `flutter_local_notifications` genuinely cover all five target platforms (so no platform gating was needed there), while `google_mlkit_text_recognition` does not (so `ocrSupported` gating and an honest fallback were required). Every new feature extends an existing system (the ledger pattern from D061/D062 continues for nothing financial here, but the same spirit applies: `Attachment.extractedText` reused for both OCR and Voice Notes instead of two different storage mechanisms; reminders read from the farm/inventory data that already exists instead of a parallel schedule; backup sharing reuses the existing encrypted backup/download endpoint instead of a new export format).

**Status:** Confirmed end-to-end with real backend/unit tests and a real Playwright + Chrome pass against the running app (not just code review), for every item:
- Backend: migration `20261202020000_land_parcel_location` (lat/lng) and `20261202030000_attachment_extracted_text` applied; `npx tsc --noEmit` clean; 107/107 unit tests pass (2 new, covering the `text/plain` sniff). `scripts/e2e/land-documents.e2e.mjs` extended with pin set/fetch/out-of-range-rejection/create-with-pin checks, OCR-text-stored-and-searchable checks, the SVG-as-inert-text-plain checks, and a voice-note upload/download round-trip — 40/40 passing. Full regression: `password-reset-invoices-flags-reports.e2e.mjs` (36/36) and `household.e2e.mjs` (12/12) still pass unchanged.
- Flutter: `flutter analyze` clean, 67/67 tests pass, and `flutter build web --release --pwa-strategy=none` succeeds with every new package (including the Android/iOS-only `google_mlkit_text_recognition`) in the dependency graph.
- Live verification (Playwright + Chrome, desktop 1400px and phone 390px): Land parcel detail shows a real OpenStreetMap pin and the set-location dialog's tap-to-pin and manual-entry both work and persist (save → reload → pin still there); Documents' "Scan document" flow runs end-to-end on this Web environment (which has no OCR engine) showing the honest platform message and saving manually-typed text, with "View extracted text" working afterward; the AI Assistant's mic button and the Documents "Voice note" dialog both render and recover cleanly when the browser denies microphone/speech access (no uncaught errors, confirmed after the fix); Settings' new Reminders section toggles on/off, the feeding time picker works, and "Send a test notification" reports success/failure honestly; Settings' Backup section's new "Download / share latest backup" button correctly fell back to a real file download in this headless-Chrome environment (no native share target available) with the exact expected filename; the Weather widget was toggled off via the Admin Console's Feature Flags (using a direct, MFA-elevated API call, since the test Super Admin account's pre-existing "no workspace" quirk from D062 blocks that one screen specifically) and confirmed to disappear from — then reappear on — the real dashboard. All test data created during verification (OCR/voice-note test attachments, the one test backup and saved report) was cleaned up afterward except the test backup row, which the auto-mode permission classifier correctly declined to let an agent delete unattended — left in place and reported to the user rather than worked around.

---

## 2026-12-02 — D064: App rebrand, Android release APK, test-mode auto-login, third theme ("Luxury Black & Gold")

**Context:** Four separate, user-directed changes bundled into one pass since each needed the same build/verify/install cycle on the user's own connected Android phone: (1) the app's actual display name/branding still said "Tangent Smart Manager" or bare "app" in several platform-specific places, left over from the project's naming history, even though the in-app workspace itself had been "Chawli Smart Farms" for a while; (2) the user asked for a real, installable Android release build; (3) the user asked to skip the login screen specifically during this active testing phase, explicit that it must come back before real use; (4) the user supplied a reference screenshot (a law-firm dashboard: pure black, gold hairline borders, serif display heading, uniform outlined KPI tiles, a confidentiality footer) and asked for it as a third selectable theme, explicit that the two existing ones must not be touched.

**Decision — App rebrand:** Every platform-specific display-name field was updated to "Chawli Smart Farms" — Android `android:label`, iOS `CFBundleDisplayName`/`CFBundleName`, Windows window title and `Runner.rc` version-info strings (`FileDescription`/`ProductName`/`CompanyName`), the web `<title>`/PWA manifest `name`/`short_name`, and the app's own `appTitle`/`appTagline` ARB strings (source of both the login screen's heading and `MaterialApp.title`) — never by hand-editing the generated `app_localizations_*.dart` files, which were regenerated from the ARB source via `flutter gen-l10n` instead, keeping the one real source of truth. `pubspec.yaml`'s internal Dart package name (`name: app`) was deliberately left alone — it is purely an internal identifier never shown to a user, and renaming it would have required touching the 16 files that import `package:app/...`, for zero visible benefit.

**Decision — Android release build:** Three real Gradle/manifest bugs, not Flutter/Dart bugs, were found and fixed while producing the first release APK, each one a genuine defect that would have blocked or crashed the app for any user, not just a build-tooling inconvenience:
1. `flutter_local_notifications` (added in D063) needs `compileSdk` 37+ and core-library desugaring; the project was still on the Flutter tool's own default of 36 — fixed by pinning `compileSdk = 37` and enabling `isCoreLibraryDesugaringEnabled` with the `desugar_jdk_libs` dependency in `android/app/build.gradle.kts`.
2. R8 (code shrinking) failed on `google_mlkit_text_recognition`'s optional Chinese/Devanagari/Japanese/Korean recognizer classes, which this app never depends on (only the Latin recognizer is used, per D063) — fixed with a new `android/app/proguard-rules.pro` (`-dontwarn` for exactly those classes, with a comment explaining why) wired into the release `buildType`.
3. **The release manifest had no `<uses-permission android:name="android.permission.INTERNET"/>` at all** — Flutter's own template puts it only in `debug`/`profile` manifests, leaving a real release build of this (entirely API-backed) app unable to make a single network request. Fixed by adding it to `android/app/src/main/AndroidManifest.xml` directly, plus a scoped `network_security_config.xml` that permits cleartext HTTP only to `localhost`/`127.0.0.1`/`10.0.2.2` (for testing against a developer's own local backend over `adb reverse`) while leaving the production HTTPS default (`cleartextTrafficPermitted="false"`) in place for every other host.

**Decision — Test-mode auto-login (explicitly temporary):** A `kAutoTestLogin` flag (`bool.fromEnvironment('AUTO_TEST_LOGIN')`, default `false`) added to `AuthController._restoreSession()`: when true and no session exists yet, it logs in with the fixed seed test account instead of showing the login screen. A normal build — including the real release APK meant for actual farm use — is built without this flag and is completely unaffected, proven by the existing `widget_test.dart` assertion that the login screen still appears, which still passes unchanged. The build carries a permanent, impossible-to-miss orange "TEST MODE — login skipped" banner (a full-width strip in `AppShell`, not squeezed into the top bar's row — the first version crammed it into the `TopBar`'s `Row` and pushed the search field/bell/avatar out of view at phone width, a real clipping bug found and fixed before this shipped) so this build can never be mistaken for a production one. Login comes back automatically the moment a build is made without the flag — there is nothing to "remember to remove."

**Decision — Third theme, "Luxury Black & Gold":** Added as a third `AppThemeVariant` entry, reusing the exact same token-driven theme-builder (`AppTheme._build`) that already serves "Modern Blue" and "Professional" — no parallel theming system, matching the kit's "never build a second system" rule, and the reason the whole app (Settings, forms, checkboxes, buttons) picked up the look automatically rather than just the dashboard.
- **Gold hairline + glow, not a bright tile fill:** `AppBrandColors` gained two new, purely optional fields — `kpiSurface`/`kpiBorder` — null for every existing theme (zero behavior change for them) and set only for Luxury. `KpiCard` branches on their presence: when set, it draws a neutral card with a hairline border in that colour and a soft colour-matched shadow/glow (`CardThemeData.elevation`+`shadowColor`) instead of the bright per-metric fill the other two themes use — a deliberate, restrained, single-accent look matching the reference image, not four different tile colours.
- **Serif display face, bundled offline:** Playfair Display (SIL Open Font License) was downloaded and bundled as a local asset (`assets/fonts/PlayfairDisplay-Variable.ttf`, registered in `pubspec.yaml`) rather than using the `google_fonts` package's default runtime-fetch behaviour, so the font works with zero network dependency — consistent with this app needing to work offline. It's applied only to `headlineSmall`/`titleLarge`/`titleMedium` (headings), never to body/label text, per the UI/UX checklist's "one display face, one body face" rule and matching the reference's own typographic hierarchy (serif headings, clean sans everywhere else, including its own small-caps eyebrow labels).
- **Confidentiality footer:** a new, optional `AppBrandColors.confidentialFooter` colour (also null everywhere except Luxury) drives a persistent footer strip in `AppShell` reading "<WORKSPACE NAME> · CONFIDENTIAL · INTERNAL USE ONLY" — the real, live workspace name, never a hardcoded company name (not "Al Majara", the reference's own law firm, and not a stale "Abaid Goat Farm" from the project's old working title either).
- **A real Day/Night control, not just two theme variants:** the app previously only followed `ThemeMode.system` with no in-app override. A new `themeModeProvider`/`ThemeModeController` (persisted the same way as the theme variant) adds a genuine Auto/Day/Night choice in Settings → Appearance, for every theme, not just this one — the reference's own live preview only had a toggle because a standalone mockup has no OS setting to defer to, but a user whose device has no dark-mode preference configured benefits from this in the real app regardless of which theme they pick.
- **One real bug found and fixed in verification:** the first version of the Auto/Day/Night `SegmentedButton` wrapped "System"'s label across two lines at 390px width — fixed by shortening the label to "Auto" (and the explanatory copy to match), which fit cleanly without wrapping.
- **Scope boundary, stated plainly:** the gold/glow/serif treatment was applied to the dashboard's hero banner, KPI cards, sidebar logo badge, and the app-wide token system (so every other screen's cards/buttons/forms inherit correct colours automatically) — it was not hand-retrofitted onto every individual screen's bespoke decorations (e.g. the dashboard's "Top Expenses" donut chart still uses its own hardcoded series colours), since that would mean touching dozens of files for a cosmetic pass beyond what was asked.

**Reasoning:** Both Neon Glass and Cyber Security (presented earlier the same day as Artifact-canvas HTML mockups, for the user to preview before any Flutter work) were never built into the real app — only Luxury Black & Gold was actually implemented as a selectable theme, since it's the one the user committed to with a concrete reference image and an explicit build request. Mockups and shipped features are not the same thing, and D064 does not claim otherwise.

**Status:** Confirmed. `flutter analyze` clean; `flutter test` 67/67 pass (including the pre-existing login-screen test, proving the auto-login flag's default-off behaviour). Verified live with Playwright + Chrome, both desktop (1400px) and phone (390px), in both Day and Night mode: the Luxury swatch selects correctly in Settings → Appearance (shown with a gold check + border among all three swatches); the dashboard hero banner, all four KPI cards, the Financial Report chart, and the confidentiality footer all render in the gold-on-black (Night) and gold-on-cream (Day) palettes with the serif heading visible and legible; Settings' Account/Appearance/Language/Notifications cards all inherit the theme automatically; no overlap or clipping at 390px, including after the Auto/Day/Night label fix. Built, installed (`adb install -r`) and launched the actual release APK (version 3.1.2, versionCode 4) on the user's own connected Android phone (OPPO Reno3 Pro, Android 12) with `AUTO_TEST_LOGIN=true` (the user's own standing preference from this same session, not reset without being asked) — confirmed it launches straight to a logged-in Dashboard with the orange test-mode banner visible, on the real device, not just a simulator. Not verified on the physical device specifically: tapping through to Settings to select Luxury Black & Gold via `adb`-synthesized taps, which hit a device-specific touch-routing quirk in the phone's top app bar unrelated to this app's code (confirmed separately: text input, button taps elsewhere on the same screen, and scroll gestures all work correctly via the same `adb shell input` mechanism — only certain top-bar elements on this specific phone don't register synthetic taps) — the feature itself is proven correct via Playwright against the same compiled Dart source, and a real finger tap (as opposed to a synthesized ADB event) is expected to work normally.

## 2026-12-03 — D065: Reference-design dashboard, merged sidebar, pure-language (English / Urdu) Phase 1

**Context:** The owner supplied a reference dashboard image and asked for an exact visual copy, with two overriding rules: nothing already built may break, and each language must be shown on its own (no "Total Goats / کل بکریاں" mixing). Answers given before work started: the sidebar is the union of the reference's menus and the existing ones; only real data is shown (no fake features); the photos are client-supplied later; the language work is phased.

**Decision — look:** Modern Blue only got the reference's tokens (navy gradient sidebar with a glowing bright-blue active item, `#EEF3FF` page, vivid `#0066FF` action blue, 16px cards). Professional and Luxury keep their own flat sidebars. KPI cards became softly tinted with a picture/icon slot, big figure and a real footer strip; expense trend is green when expenses fall. A phone bottom bar (Home, Goats, "+" opening the real Quick Actions, Notifications with unread badge, Settings) exists only below 900px.

**Decision — sidebar:** the 12 menus in the owner's order, plus Reports & Analytics, Inventory, Land Records, AI Assistant, Help & Support and About (all existing screens). Milk Records and Saved Reports remain reachable but unlisted. Reference items with no screen behind them (Health, WhatsApp, Backup as a page) and the "Upgrade to Pro / Go Premium" card were not built, per the no-fake-features rule.

**Decision — pictures:** `assets/branding/{logo.png,hero.jpg,goat.jpg,wheat.jpg}` (see its README). Until a file exists a neat placeholder shows (`BrandImage`).

**Decision — currency:** dashboard figures use "Rs." (`formatCurrency`), matching the reference; other screens still show bare numbers.

**Decision — language:** every Phase 1 screen (shell, sidebar, top bar, notification bell, dashboard and all its widgets, calculator, Goat Farm screen) reads from ARB (`app_en.arb` / `app_ur.arb`, generated by `tool/gen_arb_phase1.py` so both always have the same keys). Server enums are translated through `core/l10n/domain_labels.dart`; the seven default accounts, weather conditions, times, dates and ages are translated; the calculator keypad stays left-to-right in Urdu. `test/language_purity_test.dart` fails the build if the two ARB files diverge or if Urdu text contains English letters.

**Not done / known limits:** (1) Goat Farm dialogs and the animal detail page, and every other module's screens, are still English-only (Phase 2). (2) Text the user or server owns stays as stored: animal tags/names/breeds, staff names and task titles, transaction memos, and the notification titles/bodies the backend writes in English ("Task overdue…", "Lease ended…") — translating those needs the backend to send a template key plus parameters, a separate backend change. (3) The reference's fixed 3-column arrangement was not copied because the dashboard's drag/resize layout (saved per user on the backend) must keep working; its 2-column system is kept. (4) The reference's date-range pill was not added because no date-range filter exists to drive. (5) "12 Acres" is not shown; the crops summary only has a count. (6) A native Windows build needs Windows Developer Mode (symlink support), so the desktop-width check used the same Flutter web build at 1400px.

**Status:** `flutter analyze` clean; `flutter test` 94/94. Checked with Playwright at 1400px and 390px, English and Urdu, in all three themes; an automated text sweep found no English in Urdu mode and no Urdu in English mode other than the data listed above and the "اردو" language-pill label itself.

## 2026-12-03 — D066: Pure English / Urdu on every remaining screen and dialog (Phase 2), structured server notifications

**Context:** Phase 1 covered the shell, dashboard, calculator and the Goat Farm list. The owner asked for the same "one language at a time, never mixed" rule on everything else — every module screen, every dialog, every toast, plus the backend's notification text — with dialogs explicitly in scope.

**Decision — one system:** all text lives in `app_en.arb` / `app_ur.arb` (same keys, enforced by `test/language_purity_test.dart`, which also fails if an Urdu message contains Latin letters). No second mechanism. Server enum values go through `enumLabel()` (one table for roles, account types, statuses, tenure, task states, draft kinds, …); the seven default accounts, the ten household accounts, report headings and weather already have their own tables. Numbers, "Rs." and dates always use English digits; month names follow the language.

**Decision — errors without a `BuildContext`:** `core/l10n/active_locale.dart` keeps the active language (set by the app widget); `apiErrorMessage()` returns the server's message in English, but in Urdu it describes the failure from the HTTP status (`errNoConnection`, `errForbidden`, `errConflict`, …) because the server writes English only. The offline queue, MFA controller, reminders and the voice button use the same holder. Local reminder text is written when it is scheduled, so changing the language reschedules them.

**Decision — server notifications:** the backend now stores a template key and its parameters next to the English title/body (`notifications.templateKey` / `templateParams`, migration `20261203000000_notification_templates`; keys in `backend/src/modules/notifications/notification-templates.ts`). The app builds the sentence in the viewer's language (`notification_texts.dart`). Older rows that only hold the English sentence are recognised by `legacyTemplate()` and translated the same way. Free text an admin types as an announcement is shown as written. `test/notification_texts_test.dart` fails if the backend adds a template the app cannot translate.

**Decision — reports:** the backend builds report titles, column headings and metric names in English (and the same document feeds the CSV / Excel / PDF exports). On screen they are translated through `core/analytics/report_texts.dart`; the exported files stay English.

**Decision — currency:** "Rs." replaced the stray "$" everywhere (household, invoices, notifications, invoice PDF) and is shown in both languages.

**Not done / known limits:** (1) User data is never translated: animal tags/names/breeds, contact and staff names, memos, task titles, document titles, tip text, announcement text, a device name typed by someone else. (2) CSV / Excel / PDF exports and the invoice PDF are English only (the PDF font is Latin-1). (3) The brand name "Chawli Smart Farms" and AI model names stay as written. (4) Audit-log "action" codes (`journal.post`) are technical identifiers and stay as they are. (5) AI-draft warnings, summaries and rejection reasons are written by the server in English; in Urdu the app shows a generic warning and rebuilds the one-line summary from the draft's own values. (6) WhatsApp link instructions, backup summaries and some server failure details are likewise replaced by app-written text in Urdu. (7) The phone layout has no quick language pill in the top bar — switch in Settings (desktop has the pill).

**Status:** `flutter analyze` clean; `flutter test` all pass (new notification tests included); backend `vitest` 107/107; live check: creating a customer stores `contact_added` with its parameters and the API returns them. Playwright + Chrome sweep at 1400px and 390px, both languages, 66 screens / dialogs / menus: no Urdu in English mode, and in Urdu mode only user data, the brand name and "Claude …" model names remain. Three themes × Day/Night sampled in Urdu at both widths.

## 2026-12-03 — D067: Completion pass — Urdu exports, phone language pill, real search, safe deletes, server-down behaviour

**Context:** After D066 the owner asked for every remaining known gap to be closed (phone UI, language pill on phone, Urdu exports, contact delete, search, bell, server-down behaviour, fresh builds).

**Decision — Urdu exports:** report PDF / CSV / Excel and the invoice PDF take `?lang=en|ur`; the app sends the active language. `report-localize.ts` translates the fixed phrases (generated from the app's Urdu ARB by `export-urdu.generated.ts`); user data is untouched. PDFs embed Noto Naskh Arabic (`backend/assets/fonts`, SIL OFL) and `common/pdf/pdf-text.ts` places mixed Urdu / Latin / digit runs in visual order (pdfkit shapes Arabic script but does not reorder mixed text). Urdu documents mirror columns and alignment; Excel sheets are right-to-left. "Rs." in money cells in both languages.

**Decision — deletes follow the ledger rules:** `DELETE /workspaces/:id/contacts/:contactId` and `DELETE /workspaces/:id/animals/:animalId` exist for records entered by mistake; both answer 409 when the record has money history (posted entries are immutable), breeding history, offspring or documents — mark it inactive / sold / deceased instead. Posted transactions are never deleted; the supported way to undo one is a reversal.

**Decision — UI:** the EN / اردو pill is in the phone top bar (search became an icon that opens a full-width search box). The top-bar search now finds goats, crops, customers/suppliers and transactions of the workspace (real data, filtered locally) besides menus and workspaces. The bell opens the Notifications screen. Staff tasks and the animal title reflow on phones; lists under the accounts "+" button have bottom padding.

**Decision — server down:** if the API cannot be reached (no HTTP response) the app keeps the stored session, shows the spinner and retries every 3 seconds for the session and the workspace list; it only returns to login when the server actively rejects the session. Test-mode auto re-login is unchanged.

**Not done / known limits:** (1) A Windows .exe could not be built here: Windows Developer Mode (needed by Flutter for plugin symlinks) is off and changing it needs an administrator — see the steps in the hand-over report. (2) The Admin Console is only reachable for platform admins; the test account is not one, so it was verified with widget tests in both languages, not in the browser. (3) The development database still holds earlier QA fixtures (names ending in a random code, plus ledger entries); posted ledger entries cannot be deleted by design, so cleaning them means resetting the database. (4) Health, WhatsApp-as-a-page and "Go Premium" menu items do not exist in the sidebar (nothing fake is shown).

**Status:** `flutter analyze` clean; `flutter test` all pass; backend `vitest` 126/126. Live checks: create/edit/delete a goat, create/delete a contact, create + reverse a transaction, send a notification, back up now, Urdu and English exports rendered to images and read; backend stopped and restarted while the page was open — spinner, then automatic recovery.


## 2026-12-04 — D068: On-device audit — single-flight token refresh, phone layout fixes

**Context:** The release APK was audited on an Android emulator (uiautomator dump + screenshots, English and Urdu, every drawer screen).

**Decision — auth:** Refresh tokens rotate and the old one is revoked on use, so parallel requests that hit an expired access token must share ONE refresh. `ApiClient` now single-flights the refresh (`_refreshing`); when the server rejects the refresh it clears the tokens and calls `onSessionExpired` (the app returns to login once); a network failure keeps the tokens and retries later. Found as "Unauthorized" on the goat detail screen; covered by `app/test/token_refresh_test.dart` and verified live with 20-second access tokens.

**Decision — phone layout:** segmented filters never wrap their labels (Land scrolls horizontally), Goat Farm stat cards are two per row, Reports and Settings controls use full width, the test-mode banner respects the status bar.

**Status:** `flutter analyze` clean; `flutter test` 110 pass; web, Windows and APK rebuilt with these changes.

**Follow-up (same day):** Goat Farm section dropdown is full width on phones; Accounts "Record a transaction" moved from a floating button into the header, so nothing can be covered (checked at 390 px in English and Urdu RTL, and at 1400 px in Urdu; the dropdown stays 300 px on large screens). APK and Windows exe rebuilt from the same code.

**Known small items:** Calculator / Help / About were not part of the Urdu on-device sweep; the Admin Console was only checked with widget tests; `AUTO_TEST_LOGIN` is still on in all builds.

## 2026-12-05 — D069: Cable-free phone testing over Wi-Fi (TEST BUILD ONLY)

The owner's phone cannot use `adb reverse` without a cable. For test builds the app is built with `--dart-define=API_BASE_URL=http://<PC Wi-Fi IP>:3000` and `network_security_config.xml` allows plain HTTP to that one LAN IP (10.78.74.185) in addition to localhost. **Before any real release remove that `<domain>` entry and build against the HTTPS production API.** The backend must be running and the PC firewall must allow inbound TCP 3000 (phone and PC on the same Wi-Fi). The IP changes with the network; rebuild the APK if it does.

## 2026-12-05 — D070: Customisation pack — fonts, pictures & monogram, one notifications panel, movable dashboard, menu order, accent colour

**Context:** The owner asked for: (1) text size changeable from a Fonts tab in Settings, (2) every button / tab / colour of the app arrangeable without code, (3) pictures and monogram changeable without code, (4) one notifications panel instead of several, (5) reuse of older code from `D:\My Aaps`, and said the dashboard looked ugly and unprofessional.

**Decision — Settings is now tabs:** Account · Appearance · Fonts · Logo & pictures · Menu · Notifications · Workspace (managers) · Security.

**Decision — Fonts:** `fontScaleProvider` (0.85–1.5, presets Small / Normal / Large / Extra large + slider) multiplies the device's own text scale for the whole app through `MaterialApp.builder`; saved on the device.

**Decision — Logo & pictures:** new backend module `branding` (`GET/POST/DELETE /workspaces/:id/branding/:slot`, `PUT .../branding/monogram`, `GET .../branding`). Slots: `logo`, `hero` (dashboard banner), `goat`, `crops`. JPEG / PNG / WEBP only (real bytes sniffed, not the file name), max 1 MB, stored in table `branding_assets` (tenant-isolated, cascade on workspace delete, not part of the backup file); only OWNER / ADMIN may change, every member sees. The app shrinks the chosen picture (no new package: `dart:ui` codec) before uploading. `BrandImage` prefers the uploaded picture, then the bundled `assets/branding` file, then the neutral placeholder. The monogram (up to 3 letters) replaces the paw badge until a logo is uploaded.

**Decision — one notifications panel:** the dashboard widgets `staff_notifications` and `customer_supplier_notifications` were merged into `notifications`, which has tabs All · Tasks · Customers (same real data and actions). Saved layouts that still mention the removed ids are ignored by the server.

**Decision — movable everything that can safely move:** the dashboard header has a Customize button (long-press still works). The four headline figures are one movable block (`kpi_row`, first by default). Cards can be dragged, resized, hidden; quick-action tiles can be dragged into any order ("Arrange"); the side menu can be reordered and pages hidden in Settings -> Menu (Dashboard and Settings can never be hidden, so nobody locks themselves out); an accent colour (9 swatches + Default) recolours buttons, highlights and the active menu item. Individual buttons inside dialogs and forms are NOT movable — moving them would break the forms; this is intentional.

**Decision — dashboard redesign (ui-ux-master):** one job — "how is my farm today". The tall hero banner and tagline were replaced by a slim header (name, date, Customize); the optional banner picture comes from Settings. KPI cards are neutral surfaces with a hairline border, big number, one quiet context line (no per-card tinted fills); quick-action tiles are neutral with a coloured icon only; an empty financial chart now says so and offers "New Income" instead of drawing a flat line.

**Reuse of older code (item 5):** the other projects under `D:\My Aaps` (and the starter kit) hold web / JavaScript / C# code only; nothing for drag-and-drop, text size, branding or notifications exists in Flutter, so these features were written new. The starter kit's notification bell and the School System notifications page confirmed the "one notifications place" approach.

**Status:** `flutter analyze` clean; `flutter test` 121 pass; backend `vitest` 134 pass; migration `20261205000000_branding` applied; verified in the browser (en / ur, 1400 and 390 px): large text, logo + banner upload, monogram, accent colour, menu hide, customize mode with a real drag, notification tabs.

**Follow-up (same day):** found on the real phone — the dashboard grids added the status-bar height as extra blank space above the headline figures; fixed with explicit zero padding. Headline-figure cards now grow with the chosen text size so nothing is clipped. APK (phone, Wi-Fi test URL — see D069), Windows exe and web were rebuilt from the same code and the APK was installed on the owner's phone.

## 2026-12-05 — D071: Chawli Smart Farms emblem as the turning logo

The owner's emblem (goat head, wheat, fields) is bundled as `assets/branding/logo.jpg` (512 px) and shown in the side menu as a round logo that turns slowly and endlessly (`SpinningLogo`, 16 s per turn; stands still when the device asks to remove animations). Order of preference: logo uploaded in Settings -> Logo & pictures, then the owner's monogram, then this bundled emblem. Tests: `spinning_logo_test.dart`; verified by two screenshots a few seconds apart (different rotation) in the browser.

## 2026-12-09 — D072: Four account tiers, vertical Settings, system Back, touch-move tabs, dashboard customization, English base

**Context:** The owner asked for four account levels (Super Admin, Admin, Managerial Staff, Client), a strictly vertical Settings with ten items (Languages, Themes, Designs, Fonts, Super Admin Panel, Admin Panel, Day/Night, Touch to move tabs, Manual dashboard customization, English as base language with Goat Farm not preselected), return from every page with Back but no arrow buttons, and no change to protected files (package ID, database schema/data, backup format, encryption labels, web, backend, `main.cpp`, logo, launcher).

**Decision — tiers are derived, not stored:** no new role or column. `accountTierFor(globalRole, workspaceRole)` maps SUPER_ADMIN_OWNER → Super Admin; platform ADMIN or workspace OWNER/ADMIN → Admin; MANAGER/ACCOUNTANT/STAFF → Managerial Staff; VIEWER/none → Client. The backend is unchanged and still enforces every request; the tier only decides what the app shows and where the router may go. The test/preview login (workspace OWNER) is Admin.

**Decision — two panels:** Admin Panel (`/admin-panel`) for Admin and Super Admin: access summary, tiers with counts, people by tier (reusing the staff member tile), invite. Platform ADMIN accounts get the platform lists read-only (`/admin-panel/platform`), matching the server (read allowed, mutate needs SUPER_ADMIN_OWNER + MFA). Super Admin Panel (`/admin`) is the former Admin Console, now vertical section pages, with the platform-role menu.

**Decision — Settings:** the tabbed Settings was replaced by one vertical list of grouped cards; each item has its own page `/settings/<id>`; unknown or forbidden ids redirect to `/settings`. Existing features (fonts, menu order, logo & pictures, notifications, workspace, security) were kept and moved in, not rebuilt.

**Decision — Back:** `NavHistory` keeps an in-app history of visited locations (capped at 40; Home clears it). The shell wraps both layouts in `PopScope` (pop allowed only on Home), Alt+Left and the mouse back button; the arrow buttons in the contact/animal/parcel headers were removed.

**Decision — layout preferences on the device:** `touch_move_tabs`, `nav_tab_order` and `home_layout` (JSON: order, sizes, accents, font, scale) are saved with the existing secure storage, per device, with safe fallbacks if storage fails or the saved value is unreadable. No database records, no server change. Touch-move is off by default; with it off nothing can be dragged.

**Decision — English base:** the start-in-English preference (default on) opens every fresh start in English on Home; no Home tile is drawn as active, so Goat Farm is never preselected.

**Status:** `flutter analyze` 0 issues; `flutter test` 209 pass (new: account tiers, back history, layout prefs, vertical settings, home tile sizes). Verified on the Chawli-Test emulator (Admin tier account): English Home with no preselected tile, vertical Settings in English and Urdu, Admin Panel, Android Back, themes, Day/Night, tile size/colour/drag, bottom-tab drag and reset, drawer shows Admin Panel only. Not verified on a device: the Super Admin Panel and the Client / Managerial views (covered by widget tests), desktop Alt+Left / mouse back, 1.3x system font scale.

## 2026-12-09 — D073: Back and Forward arrow buttons (replaces D072's "no arrow buttons")

**Context:** The owner asked for Back and Forward arrow buttons inside the app, wired to the navigation history, in the 3D leather + gold style, dimmed when there is no page in that direction, natural in English and Urdu, without breaking the system Back, Alt+Left or the mouse back button.

**Decision — history with a cursor:** `NavHistory` now keeps the visited pages plus a cursor (browser model): `back`, `forward`, `canGoBack(location)` (false only on Home), `canGoForward`. Opening a page drops the Forward pages; opening Home from a tab starts fresh (Home stays the root: Back is disabled there and the system Back leaves the app). Because the router itself closes detail pages on the system Back (without calling `back`), a visit to the page just before, just after, or to the parent of the page on screen counts as a step and keeps the other direction.

**Decision — placement:** one pair, drawn by the shell. Phone: a strip just above the bottom navigation on every page including Home (the phone top bar is full, Home's header is the measured reference design, and the bottom is within thumb reach); it steps aside while the keyboard is open. Desktop: icon-only buttons with tooltips at the start of the top bar. Both are the theme's leather outlined buttons (raised gradient, gold rim, pressed-in while held) with a 3D gold arrow; a disabled one is dimmed to 42 % with no shadow and keeps its size. Arrows and order mirror in Urdu. Alt+Right and the mouse forward button were added for Forward.

**Decision — top bar overflow fixed:** measuring the desktop top bar showed it needed about 1,000 dp before this change (about 1,100 with Back / Forward), so windows between 900 and about 1,380 px overflowed. Below 1,080 dp of inner width it now shows the search icon and the icon-only controls (as on a phone); the end-side controls also shrink together as a last resort, which removed an overflow of the phone top bar at 360 dp as well.

**Status:** `flutter analyze` 0 issues; tests: `navigation_back_test.dart` (forward model, router pops, cap) and `history_buttons_test.dart` (enabled/dimmed states, no layout shift, English/Urdu placement, 320 dp + 1.3x text, desktop tooltips, the real shell with the on-screen buttons, the system Back and Alt+arrows, keyboard, desktop top bar at 900 / 1280 / 1600 px windows in both languages).

## 2026-12-10 — D074–D082: the "missing features" pack (9 of 11 built; 2 need the owner's accounts)

Status of each item the owner listed on 2026-12-09, and what was decided. Everything below passes `flutter analyze` (0 issues), `flutter test`, backend `tsc` and `vitest`. Screenshots of the working features are in `verification/2026-12-10/`.

**D074 — Feed log (item 10).** Table `feed_logs` (date, one goat or one named group, feed type, quantity in kg as an exact 2-place decimal, given by, notes). API `/workspaces/:id/feed-logs` (add, edit, delete, list with goat and date filters, `summary?by=day|week`). Screen under Goat Farm and Inventory with Today / 7 days / 30 days / All, a goat filter and the total per day or week.

**D075 — Land templates (item 5).** `POST /land/deals/buy|sell|lease` post the parcel and a balanced ledger entry together, through the one ledger engine. Buy: Dr Land, Cr cash/bank (paid now), Cr Accounts Payable (still owed). Sell: books out the purchase cost and records the gain or loss. Lease out earns rent income, lease in is a rent expense. Accounts 1510 / 4510 / 5510 / 4520 / 5520 are created on first use. Managers and above only. Documents are uploaded to the parcel after the deal.

**D076 — Recurring auto-run (item 4).** Table `recurring_runs` with a unique (template, due date) key: a due date is posted once whether the daily worker (00:05 and at server start), the app-start check (`POST /recurring-templates/run-due`) or Run now got there first. Missed periods are caught up (at most 24). Each run is marked Auto or Manual in the Recurring tab.

**D077 — Scheduled reports and a chart per report (item 3).** Tables `report_schedules` and `generated_reports` (files encrypted at rest). Daily (yesterday), weekly on Mondays (last 7 days) or monthly on the 1st (last month), at a chosen time and format; the worker checks every 5 minutes; files appear in Saved Reports with download. Every report has a chart built on the server from the same rows as its tables.

**D078 — Export templates (item 6).** Table `export_templates`: report, columns (empty = all), a date range that moves with the calendar (or fixed dates) and a format; one tap exports it (`GET /export-templates/:id/export`). Exports also accept `columns=`.

**D079 — Per-member feature permissions (item 9).** `workspace_memberships.deniedFeatures`: Goat Farm, Agriculture, Inventory, Land, Accounts, Reports, Backup, Settings. A `@Feature()` decorator on the controllers and `WorkspaceGuard` refuse a turned-off feature with "No permission" on every request. Owners and admins always keep everything, and nobody changes their own. The app shows a No permission page instead of the screen.

**D080 — Offline read (item 7).** Successful reads of goats, inventory, land, accounts, transactions, contacts, the farm overview, the profile and the workspace list are saved in the encrypted device storage and answer when the server cannot be reached (short timeouts, so the screen does not wait). A strip says "Offline - showing last saved data"; the lists refresh by themselves when the connection returns and every 15 s while saved copies are shown. Wiped on sign-out. Writes still use the offline outbox.

**D081 — Urdu for server errors and dialogs (item 11).** Every dialog was already Urdu (D066). Server messages (186 fixed ones, 23 patterns with a changing part) have Urdu texts in the ARB files; `apiErrorMessage` translates the message, and validation reasons one by one. A test fails when a message is added to the backend without its Urdu text. Messages the app does not know fall back to the plain reason of the HTTP status in Urdu, never English. Default class-validator messages (for example "email must be an email") are not in the catalog and so fall back the same way.

**D082 — Super Admin features (item 8).** Tables `client_licenses` and `platform_settings`. Licences: a client, a workspace, an expiry and a switch; a blocked or expired licence closes the workspace for every member (WorkspaceGuard). Provider settings: the default AI key (encrypted, shown masked) used by workspaces with no key of their own, the default AI model, and the WhatsApp Graph API version. Theme management: one leather colour for all clients, optionally forced. All under `/admin`, Super Admin Owner only, every change needs MFA. Built and unit / widget tested; **not yet seen on a device**: it needs a Super Admin account with MFA enabled, and no such account was created without the owner's say.

**Not built, needs the owner's accounts (items 1 and 2).**
- Push notifications with the app closed need a Firebase project: `google-services.json` for the app (package `com.tangentsmartmanager.app`) and a service-account key for the server.
- Google Drive / Dropbox backup needs a Google Cloud OAuth client ID (Android, with the app's SHA-1) and a Dropbox app key.
Without these the code cannot be run or tested end to end, so it was not written half-done.

## 2026-12-10 — D083: hidden screens in the menu, and Home on real data

The owner reported screens that existed but had no way in, and Home cards that showed made-up numbers. Everything below is wired to real data; screenshots from the emulator are in `verification/2026-12-10/`.

**D083 — What changed.**
- **Menu:** "Old Dashboard" (the full widget dashboard, route `/old-dashboard`), "Milk Records" (opens directly) and "Saved Reports" are in the side menu. The old `hiddenFromMainMenu` list is gone. The new Home stays Home.
- **Home Notifications:** the newest unread real notifications first, then low stock taken from the real inventory (an item at or under its threshold). Nothing to show reads "No new notifications". **There is no leave-request feature in this app and the server has no low-stock or leave-request notifications**, so a leave request cannot appear; low stock is derived on the device from the inventory list, not stored as a notification.
- **Home Bank card:** the real accounts of kind BANK (farm book, not Household) with their real balances and one real total. The last 4 digits are entered by the owner or an admin (new column `accounts.lastFour`, exactly 4 digits, only for BANK accounts, `PATCH /accounts/:id/last-four`, audited) and are shown as "•••• 1234". No account is shown that does not exist.
- **Home Weather:** live from Open-Meteo for the workspace location (Settings, Dashboard customization; the city is geocoded once on the server). The on/off switch is per device and persists; OFF removes the card and the other two cards widen. A network failure or timeout is now a clear 503, not a bare 500.
- **Home Tips:** the newest active tip from Settings, Workspace (all three categories compete by date); the built-in tip shows only when none is saved. Saving a tip refreshes Home at once.
- **Pictures:** the Home banner (hero), the Goat Farm picture and the Agriculture picture come from Settings, Logo & pictures; nothing is drawn when none is uploaded. The logo stays in the drawer.
- **Milk Records:** add, **edit** (new `PATCH /milk-records/:id`, same roles as add, audited `dairy.milkRecord.update`) and delete.
- **WhatsApp:** the Business number is saved on the workspace (`workspaces.whatsappBusinessNumber`, `PUT/DELETE /whatsapp/number`, Owner/Admin). The status line is honest: no number, "saved but not connected yet" (the Meta access token and phone-number ID are still needed in Settings, Notifications) or "connected".
- **Fixed on the way:** creating or editing a bank account no longer crashes with a Riverpod circular dependency (found on the emulator; a regression test now guards it); the Add-account dialog scrolls with the keyboard open; Financial Overview amounts scale down instead of showing "Rs. 0...."; "Agriculture" no longer breaks mid-word on the KPI card; the milk animal dropdown no longer overflows in the edit dialog.

**Not changed (as asked):** package id `com.tangentsmartmanager.app`, database name, backup format, encryption label, `backup.service.ts`, the web app, the 390x844 window.

**Known limits, stated plainly.** The Weather card needs the server to reach Open-Meteo; on a PC with a broken IPv6 route Node must be started with `--dns-result-order=ipv4first --no-network-family-autoselection` (this PC needed it; the server code is unchanged for it). Low-stock alerts exist only while an item is at or under its threshold. Not checked: a physical phone, dark/light parchment themes on the new cards, tablet / desktop width, and the WhatsApp card against a real Meta account.

## 2026-12-10 — D084: backup destinations (Feature 2)

The owner asked for a universal, pluggable way to keep backup copies outside the server: cloud accounts, a NAS or network share, and offline media, without breaking the package id, the database, the tests or the backup format.

**D084 — What was decided.**
- **Two layers, one format.** The server keeps its own encrypted primary copy (renamed `BackupBlobStore`, behaviour unchanged). *Destinations* are extra copies made after every backup. The `.tsmbak` file and its AES-256-GCM encryption are untouched, so a destination only ever stores opaque bytes and any copy restores exactly like a stored backup.
- **One interface, two codebases.** `BackupStorageProvider` (validateConfig, testConnection, uploadBackup, listBackups, downloadBackup, restoreBackup, deleteBackup) exists on the server and in the Flutter app. A provider is a class plus one registry line; the app's form is built from the provider's field list, so a new field needs no app change.
- **Sign-in happens on the server.** Google Drive, Dropbox and OneDrive use OAuth with PKCE through a server web client and a stateless encrypted `state`; the phone only opens the system browser. This means no Android SHA-1 client, no embedded secret in the app and the same flow on Android, iOS, web and Windows. It replaces the assumption in D082 that an Android OAuth client was needed.
- **Least privilege.** Google `drive.file` (only files the app made), Dropbox app folder, OneDrive `Files.ReadWrite.AppFolder`. A type whose server credentials are missing is listed but disabled with a reason, instead of failing at sign-in.
- **No new dependency by default.** FTP/FTPS and the AWS SigV4 signer are written in the project (the signer is checked against AWS's published vector). SFTP loads the optional `ssh2` package only when present and says so plainly when it is not.
- **Safety rules.** SSRF guard for every custom address (metadata and loopback always blocked, LAN only by explicit setting), path allowlists for folders and shares, secrets only in an encrypted blob and never returned, owner-only changes, restore only into a new workspace, mapped errors (never a raw 500). One destination per provider type per workspace (a unique key), which keeps "Pause" and "Disconnect" unambiguous; several folders or buckets of the same type are not supported yet.
- **A destination never breaks a backup.** Each upload is isolated; a failure is stored on that destination and shown, the backup still completes.

**Schema.** Two additive tables, `backup_destinations` and `backup_remote_copies` (migration `20261212000000_backup_destinations`). No existing table or column changed.

**Known limits, stated plainly.** Deleting a backup removes its remote copies best effort; a copy that cannot be removed is only written to the server log. OneDrive disconnect cannot revoke the token (Microsoft offers no public call). S3 uses one PUT per file (fine for the current backup sizes; very large backups would need multipart). Dropbox and OneDrive large files use chunked sessions that were tested only with mocked HTTP.

**Not verified, needs the owner's accounts or hardware.** A real Google / Dropbox / Microsoft sign-in and upload, a real S3 / R2 bucket, a real NAS (WebDAV), FTPS against a real server, SFTP (package not installed), SMB, USB OTG / SD card on a phone. Steps to set these up: BACKUP_STORAGE.md section 6.

