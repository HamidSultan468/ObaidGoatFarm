# Chawli Smart Farms

Chawli Smart Farms is a multi-tenant financial and business management platform for Android, iOS, Web, and Windows. The long-term product scope includes personal and household finances, business records, land management, inventory, and goat-farm management.

The repository currently contains a Flutter client and a NestJS API backed by PostgreSQL. Development is phase-based; the existence of a planned module in a design document does not mean that module is implemented. **Use [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) as the source of truth for what has actually been built and verified.**

## Start here

Before making a change:

1. Read [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) for verified functionality and blockers.
2. Read [PHASES.md](PHASES.md) for the six delivery groups, and [WORKFLOW.md](WORKFLOW.md) for the repository's development process.
3. Check [DECISIONS.md](DECISIONS.md) before changing an architectural choice.
4. Trace the existing code path before assuming the documentation describes current behavior.

## System at a glance

```mermaid
flowchart LR
    subgraph Clients["Flutter client (one Dart codebase)"]
        Android["Android"]
        iOS["iOS"]
        Web["Web"]
        Windows["Windows"]
        Core["Shared UI, routing, state, API and session handling"]
        Android --> Core
        iOS --> Core
        Web --> Core
        Windows --> Core
    end

    Core -->|"HTTPS / JSON; JWT access token"| API["NestJS REST API"]
    API --> Common["Cross-cutting: config, guards, validation, audit, errors"]
    API --> Modules["Implemented: auth, workspaces, health"]
    API --> Domain["Accounting, farm, land, documents, reports, integrations"]
    Common --> Prisma["Prisma 7 + PostgreSQL adapter"]
    Modules --> Prisma
    Prisma --> DB[("PostgreSQL")]
```

```mermaid
sequenceDiagram
    actor User
    participant UI as Flutter screen
    participant State as Riverpod controller
    participant Repo as Repository
    participant Client as Dio ApiClient
    participant API as NestJS API
    participant DB as PostgreSQL via Prisma

    User->>UI: Submit login or workspace action
    UI->>State: Invoke action
    State->>Repo: Call repository method
    Repo->>Client: Send HTTP request
    Client->>API: JSON request (+ access token when authenticated)
    API->>DB: Validate and execute service operation
    DB-->>API: Result
    API-->>Client: JSON response or normalized error
    Client-->>Repo: Response
    Repo-->>State: Typed model or error
    State-->>UI: Updated state
```

The second diagram shows the usual feature path. Auth restoration, refresh-token retries, and workspace selection add steps described in [Client request and session flow](#client-request-and-session-flow).

## Repository structure

```text
.
├── app/                         Flutter application
│   ├── lib/
│   │   ├── core/
│   │   │   ├── api/             Shared Dio client and secure token storage
│   │   │   ├── auth/            Authentication models, repository, and state
│   │   │   ├── accounting/      Accounting API models and controllers
│   │   │   ├── farm/            Goat-farm models and API repository
│   │   │   ├── land/            Land and parcel models and API repository
│   │   │   ├── documents/       Attachment upload/download support
│   │   │   ├── offline/         Connectivity and outbox persistence
│   │   │   ├── router/          go_router routes and redirect policies
│   │   │   ├── theme/           Themes, colors, typography, and widgets
│   │   │   └── l10n/            English/Urdu ARB sources and generated classes
│   │   ├── features/
│   │   │   ├── auth/            Login and password-reset screens
│   │   │   ├── dashboard/       Real-data dashboard and widgets
│   │   │   ├── accounts/        Chart of accounts and transactions
│   │   │   ├── goat_farm/       Herd, breeding, health, and schedules
│   │   │   ├── land/            Parcels and parcel details
│   │   │   ├── reports/         Financial and operational reports
│   │   │   ├── shell/           App shell, sidebar, top bar, search
│   │   │   └── settings/        Profile, MFA, sessions, and preferences
│   │   └── main.dart            Flutter entry point
│   ├── test/                    Flutter widget and localization tests
│   ├── android/, ios/, web/, windows/  Platform runners
│   └── pubspec.yaml             Dart SDK and Flutter dependencies
├── backend/
│   ├── prisma/
│   │   └── schema.prisma        PostgreSQL data model
│   ├── src/
│   │   ├── common/              Guards, decorators, audit, errors, money, crypto
│   │   ├── config/              Runtime configuration and environment validation
│   │   ├── modules/
│   │   │   ├── auth/            Registration, login, MFA, sessions, password reset
│   │   │   ├── workspaces/      Tenant and membership management
│   │   │   ├── accounting/      Accounts, ledger, reports, budgets, recurring entries
│   │   │   ├── farm/            Animals, breeding, health, weights, and overview
│   │   │   ├── land/            Parcels, area conversion, lease, and profitability
│   │   │   ├── documents/       Encrypted attachment storage
│   │   │   ├── notifications/   Rules, scheduling, delivery, and email
│   │   │   ├── ai/              Provider gateway and extraction
│   │   │   ├── backup/          Encrypted backup format and storage
│   │   │   └── ...              Analytics, admin, inventory, invoices, WhatsApp, and more
│   │   ├── prisma/              Prisma module, service and seed
│   │   ├── app.module.ts        Root module and global providers
│   │   └── main.ts              HTTP bootstrap and global middleware
│   ├── test/                    End-to-end test files
│   └── package.json             Backend scripts and dependencies
├── *.md                         Architecture, requirements, delivery and module docs
├── docker-compose.yml           Local production-like PostgreSQL and backend stack
└── tools/launcher/              Windows local web-launcher scripts
```

The tree reflects the current implementation, not the eventual target. Many domain modules are already implemented, but open items still exist in their feature documents. Consult [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) before assuming a module or workflow is complete. Flutter organizes shared infrastructure under `core/` and route-visible screens under `features/`; do not assume every feature already has separate `data/`, `domain/`, and `presentation/` folders.

## Architecture and technologies

### Flutter client

- **Flutter / Dart** provide the shared application and platform UI.
- **Riverpod** manages authentication and workspace state and exposes dependencies.
- **go_router** maps routes and redirects users based on session and workspace state.
- **Dio** is the shared HTTP client. `ApiClient` centralizes the API base URL, access-token handling, refresh-and-retry behavior, and token persistence.
- **flutter_secure_storage** backs the token storage abstraction.
- **intl** and Flutter localization packages support the English/Urdu localization direction.

The app entry point creates a `ProviderScope`, then `MaterialApp.router` obtains its router from Riverpod. English and Urdu locales are registered. Locale registration alone is not proof that every screen is translated or that Urdu right-to-left behavior has been fully verified; check project status before treating localization as complete.

### NestJS backend

- **NestJS 12 / TypeScript 6 (ES modules)** structure the HTTP API into modules, controllers, and injectable services.
- **class-validator / class-transformer** validate and transform request DTOs through a global `ValidationPipe` configured to reject unknown fields.
- **Passport JWT** and Nest guards provide authentication and route-level authorization.
- **Helmet**, CORS configuration, and a global **ThrottlerGuard** provide HTTP security headers, origin policy, and a default rate limit of 100 requests per 60 seconds.
- **Vitest** runs unit tests; **oxlint** is the configured linter.

`main.ts` creates the Nest application, installs Helmet and CORS, enables the global validation pipe and shutdown hooks, then listens on `PORT` (3000 by default). `AppModule` loads and validates configuration, registers Prisma and feature modules, then applies the global throttle guard, JWT guard, audit interceptor, and normalized exception filter.

### Persistence and financial integrity

- **PostgreSQL** is the relational datastore.
- **Prisma 7** defines the schema and queries the database through `@prisma/adapter-pg`; the CLI connection URL is configured in `backend/prisma.config.ts`.
- Tenant identity is represented by a `Workspace` and a user-to-workspace `WorkspaceMembership`. Workspace access is resolved server-side by `WorkspaceGuard`, not trusted solely from a client-supplied tenant identifier.
- The schema includes identity, sessions, audit logs, workspaces, memberships, accounting, farm, land, documents, invoices, inventory, notifications, backups, and related domain records.
- **decimal.js** backs the shared `Money` value object. Financial amounts must not use JavaScript floating-point arithmetic. Use the ledger posting and reversal services rather than writing journal data directly.

Read [ARCHITECTURE.md](ARCHITECTURE.md), [DATA_MODEL.md](DATA_MODEL.md), [SECURITY.md](SECURITY.md), and [DECISIONS.md](DECISIONS.md) for the detailed rationale and design constraints.

## Component architecture

### Flutter component layers

```mermaid
flowchart TD
    Screen["Feature screen / dialog"] --> Controller["Riverpod controller"]
    Controller --> Repository["Feature repository"]
    Repository --> Api["Shared ApiClient"]
    Api --> Backend["NestJS REST endpoint"]

    Controller --> Model["Immutable-ish Dart model"]
    Screen --> Widget["Reusable feature widgets"]
    Screen --> L10n["ARB localization / active locale"]
    Screen --> Theme["Theme and font-scale providers"]

    Auth["AuthController"] --> Storage["Flutter secure storage"]
    Workspace["WorkspaceController"] --> Auth
    Router["go_router"] --> Auth
    Router --> Workspace
```

The Flutter application does not require one uniform `data/domain/presentation` folder structure for every feature. Keep the following conventions instead:

- Put cross-feature infrastructure in `app/lib/core/`.
- Put route-visible UI and feature widgets in `app/lib/features/<feature>/presentation/`.
- Put API access behind a repository or an injectable notifier/controller.
- Put HTTP and authentication behavior in `ApiClient`; do not construct separate Dio clients in feature screens.
- Put route, auth, workspace, and feature-flag redirects in `app/lib/core/router/app_router.dart`.
- Put durable user-facing text in ARB localization resources for both English and Urdu.
- Put platform differences behind the existing runner folders or a platform package, not in a screen.

### NestJS module anatomy

```mermaid
flowchart LR
    Client["HTTP client"] --> Controller["controller.ts"]
    Controller --> DTO["*.dto.ts"]
    DTO --> Pipe["ValidationPipe"]
    Pipe --> Service["*.service.ts"]
    Service --> Business["Domain rules / Money / crypto"]
    Business --> Prisma["PrismaService"]
    Prisma --> Database[("PostgreSQL")]
```

Each backend domain normally follows this shape:

```text
backend/src/modules/<domain>/
├── <domain>.module.ts        Module providers and Nest imports
├── <domain>.controller.ts    Route declarations and authorization metadata
├── <domain>.service.ts       Business logic and Prisma transactions
├── dto/                      Validated request and query shapes
└── *.spec.ts                 Focused unit tests for service or utility behavior
```

Keep these responsibilities separate:

- Controller: HTTP shape, route metadata, guards, and parameter extraction.
- DTO: input validation and type/amount shapes.
- Service: tenant checks, business rules, idempotency, transactions, and Prisma calls.
- Prisma: persistence only; do not implement domain authorization outside a guard/service boundary.
- Utility: pure calculations that can be tested without a database.
- Interceptor/filter: cross-cutting audit, idempotency, or error behavior.

### Authentication and tenant boundaries

```mermaid
sequenceDiagram
    participant C as Flutter
    participant G as JWT guard
    participant W as Workspace guard
    participant R as Roles guard
    participant S as Domain service
    participant P as Prisma/PostgreSQL

    C->>G: Bearer access token
    G-->>C: 401 if token is missing or invalid
    G->>W: Request with authenticated user
    W->>P: Resolve active workspace membership
    P-->>W: Membership and workspace role
    W-->>R: membership + workspaceId on request
    R->>R: Check @Roles metadata
    R->>S: Authorized domain operation
    S->>P: Tenant-scoped Prisma operation
    P-->>C: Result or normalized error
```

Never use a client-provided workspace ID as authorization proof. Every tenant-scoped route must resolve membership on the server. Pair `WorkspaceGuard` before `RolesGuard` when a route uses both; global guards must not assume workspace membership was already attached.

## Working on a new feature or phase

Use this workflow for every new backend or client capability:

1. Read [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), [FEATURES.md](FEATURES.md), and the matching domain document.
2. Confirm the status in code: search the route/module, repository/controller, screen, schema, and tests rather than trusting an old checklist.
3. Record a missing architectural decision in [DECISIONS.md](DECISIONS.md) before introducing a new pattern.
4. Trace one end-to-end scenario, including success and expected denial/error cases.
5. Implement or update the schema and migration, backend module/guard/validation, API contract, client repository/controller, screen, and localization.
6. Add focused tests at the lowest useful layer, then add integration or live verification for the complete flow.
7. Update the relevant requirement/status documentation only after the feature has been run or tested.

### Backend implementation checklist

- Add a DTO for every request body/query shape.
- Reject unknown fields; do not enable implicit numeric conversion for financial or measured values.
- Use decimal strings in JSON for money and exact measurements.
- Use `WorkspaceGuard` for tenant resources and `RolesGuard` for role-gated mutations.
- Use `GlobalRolesGuard` and MFA guards for platform-owner operations.
- Apply idempotency or ledger validation when retry and balance safety matter.
- Use Prisma transactions for any operation that writes multiple related records.
- Return no tenant resource or existence detail to a caller who lacks membership.
- Add audit behavior for sensitive mutations and never log secrets or access tokens.
- Add unit tests for pure rules and service tests or E2E tests for tenant/permission behavior.

### Flutter implementation checklist

- Start from the current route and controller, not a standalone demo widget.
- Use a feature repository or existing repository pattern for HTTP access.
- Keep loading, success, and failure states explicit.
- Use `ApiClient` for authentication, refresh, and device headers.
- Honor route feature flags and role/workspace redirect rules.
- Use existing theme and localization helpers; do not hard-code new English copy into screens intended for localization.
- Use exact decimal formatting helpers for money and domain measurements.
- Add widget tests for validation and repository calls; test authorization-visible UI plus backend-enforced permissions.
- Verify narrow and wide layouts; a passing analyzer run does not prove responsive rendering.

### Database and migration checklist

```mermaid
flowchart LR
    Edit["Edit Prisma schema"] --> Generate["npx prisma generate"]
    Generate --> Migrate["Create migration"]
    Migrate --> Apply["Apply against local database"]
    Apply --> Verify["Test schema behavior"]
    Verify --> Commit["Commit schema and migration"]
```

- Back up or isolate local data before destructive migration experiments.
- Never edit a migration solely to hide a local database mismatch.
- Regenerate Prisma after schema changes.
- Add workspace ownership fields and indexes to tenant-scoped data.
- Put posted financial corrections through reversal/adjustment flows, never direct update/delete behavior.
- Verify migration status and a healthy `/health` response after applying changes.

## Implemented code flow

### Client request and session flow

1. `main.dart` starts the app in Riverpod's `ProviderScope`.
2. `routerProvider` watches auth and workspace state. Unauthenticated users are directed to `/login`; users without a workspace are directed to `/create-workspace`.
3. On startup, `AuthController` checks secure token storage. If a session is present, it asks `AuthRepository` to fetch `/auth/me`.
4. Feature controllers call repositories. Repositories use the shared `ApiClient` rather than creating independent HTTP clients.
5. `ApiClient` attaches the access token to authenticated requests. When a non-auth endpoint returns 401, it tries `/auth/refresh`, saves the rotated token pair, and retries the original request. If refresh fails, it clears local tokens.
6. After authentication, `WorkspaceController` loads `/workspaces`. The workspace switcher updates the selected tenant; every subsequent tenant-scoped request must use the selected, server-authorized workspace.
7. Controllers publish success or failure state for screens to render. Add tests for both the successful path and expected failure states when changing this flow.

### Backend request flow

```mermaid
flowchart TD
    Request["HTTP request"] --> Throttle["Global rate limit"]
    Throttle --> Public{"Route marked @Public?"}
    Public -->|No| JWT["Global JWT authentication"]
    Public -->|Yes| Pipe["DTO validation / route handler"]
    JWT --> Pipe
    Pipe --> Workspace{"Tenant-scoped route?"}
    Workspace -->|Yes| Membership["WorkspaceGuard resolves active membership"]
    Workspace -->|No| Controller["Controller"]
    Membership --> Role{"Role metadata required?"}
    Role -->|Yes| Roles["RolesGuard checks resolved membership role"]
    Role -->|No| Controller
    Roles --> Controller
    Controller --> Service["Service applies business rules"]
    Service --> Prisma["Prisma query"]
    Prisma --> DB[("PostgreSQL")]
    DB --> Audit["AuditInterceptor records mutating request"]
    Audit --> Response["JSON response"]
    Pipe -. "Error" .-> Filter["HttpExceptionFilter adds normalized error and correlation ID"]
    Controller -. "Error" .-> Filter
    Service -. "Error" .-> Filter
    Filter --> ErrorResponse["Normalized error response"]
```

`RolesGuard` is route-level and must run after `WorkspaceGuard`, because it reads the membership that the workspace guard attaches to the request. Routes that need both use `@UseGuards(WorkspaceGuard, RolesGuard)`. Public endpoints must be explicitly marked with `@Public()`, and DTOs should use validation decorators. Preserve these conventions when adding endpoints.

## Getting started

### Prerequisites

- Node.js and npm compatible with the backend lockfile.
- A running PostgreSQL instance for backend runtime, migrations, and database-backed integration tests.
- Flutter stable SDK compatible with `app/pubspec.yaml`.
- Platform tooling for the target you want to run. iOS builds require macOS and Xcode.

See [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) for machine-specific setup or verification blockers. Do not copy real credentials into source control.

### Backend

In PowerShell:

```powershell
cd backend
npm ci
Copy-Item .env.example .env
```

Edit `backend/.env` with a local PostgreSQL `DATABASE_URL`, a 64-character hexadecimal `ENCRYPTION_KEY`, and strong JWT secrets. The checked-in `.env.example` documents the required variables and example expiry formats. Keep `.env` private and never paste its values into logs, issues, or chat.

Then generate the Prisma client, create/apply the initial migration when setting up a new local database, and start the API:

```powershell
npx prisma generate
npx prisma migrate dev --name init
npm run start:dev
```

The API listens on `http://localhost:3000` unless `PORT` is changed. The development server watches backend source changes. The browser client's CORS origin must be allowed by `CORS_ORIGIN`; set it to the exact origin printed by `flutter run -d chrome` (a comma-separated allowlist is supported by the server).

### Flutter app

In another terminal:

```powershell
cd app
flutter pub get
flutter run -d windows
```

Other supported targets include `chrome`, `android`, and `ios` (iOS requires macOS). The default API URL is `http://localhost:3000`. To point the app to a different host:

```powershell
flutter run -d windows --dart-define=API_BASE_URL=http://localhost:3000
```

For Android emulators or physical devices, `localhost` refers to the device itself, not necessarily the development computer. Use the emulator's host-loopback address or the computer's reachable LAN address as appropriate, and ensure the backend and firewall allow that connection.

### Desktop shortcut (Windows, local use)

`tools/launcher/` opens the app from a desktop icon without any terminal:

- `start-tangent.ps1` checks PostgreSQL, starts the backend (port 3000) and a local-only web server for `app/build/web` (port 8770) if they are not already running, then opens the app in its own Chrome/Edge app window. Logs go to `backend/logs/`.
- `stop-tangent.ps1` stops those two `node` processes (and nothing else on those ports).
- `make-icon.ps1` regenerates `tangent.ico` and the web app icons from code.

Prerequisites: `npm run build` in `backend/` and `flutter build web` in `app/` (rebuild after code changes). Create the shortcut with target:

```text
powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "<repo>\tools\launcher\start-tangent.ps1"
```

and icon `<repo>\tools\launcher\tangent.ico`. This uses the web build because the native Windows build needs Developer Mode (see IMPLEMENTATION_STATUS.md).

## Verification commands

Run the narrowest checks that cover your change, then broaden them if a failure suggests a wider regression.

```powershell
# Backend, from backend/
npx tsc --noEmit
npm test
npm run lint
npm run test:e2e

# If the Prisma schema changed, from backend/
npx prisma generate
npx prisma migrate dev

# Flutter, from app/
flutter analyze
flutter test
```

Database-backed backend startup, migrations, and end-to-end tests require a reachable PostgreSQL database and valid environment configuration. Unit tests that do not access the database can run independently. For UI behavior changes, also run the app on the relevant target and exercise the full user path; analyzer and widget tests do not prove a live backend flow.

### Test matrix

| Change type | Minimum verification | Recommended additional verification |
|---|---|---|
| Pure utility/calculation | Unit test next to the utility | Property or boundary test for decimal/units/rounding |
| DTO or HTTP validation | Unit/E2E test for accepted and rejected payloads | Live request with wrong type, extra field, and missing field |
| Tenant-scoped endpoint | Owner/member/non-member E2E cases | Revoke membership or switch workspace and retest |
| Role-gated endpoint | Unit/E2E test for every permitted and denied role | MFA/step-up test for critical owner operations |
| Financial posting/reversal | Ledger unit test plus database-backed E2E test | Balance, reversal, idempotency, and foreign-account checks |
| Prisma schema/migration | Migration plus `prisma generate` | Full migration from clean database and local Studio inspection |
| Flutter controller/repository | Widget/unit test with fake repository | Live target test for 401, refresh, and session expiry |
| Screen/navigation | Widget test or analyzer | Chrome/window resize plus narrow and wide screenshots |
| Localization | Flutter l10n test | Render key screens in Urdu and inspect RTL layout |
| Offline/sync change | Outbox unit test | Live network-loss/reconnect scenario on a real target |

## Debugging pattern for any phase

Use the same evidence-first loop for a UI issue, API failure, data defect, migration problem, or later-phase module:

```mermaid
flowchart LR
    Status["1. Confirm implemented status"] --> Reproduce["2. Reproduce one case"]
    Reproduce --> Trace["3. Trace UI to database"]
    Trace --> Boundary["4. Find first failing boundary"]
    Boundary --> Config["5. Check environment and configuration"]
    Config --> Fix["6. Add smallest complete fix"]
    Fix --> Test["7. Add regression coverage"]
    Test --> Verify["8. Verify and update documentation"]
```

1. **Establish the baseline.** Read [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md), the relevant phase/module document, and `git status`. Identify whether the behavior is implemented, planned, or blocked. Keep unrelated worktree changes intact.
2. **Reproduce one concrete case.** Record the target platform, exact action, expected result, actual result, and whether it is repeatable. Use non-sensitive test data.
3. **Trace the request across layers.** Start at the UI/widget, then follow controller/state, repository, `ApiClient`, HTTP route, guard, controller, service, Prisma, and database. Do not skip layers based on assumptions.
4. **Find the earliest failing boundary.** Use Flutter output or browser console for client issues; backend terminal output for server errors; HTTP status/body for API behavior; Prisma/database logs for persistence. The backend error response includes a `correlationId`; use it to locate the corresponding server log.
5. **Check configuration and environment.** Confirm the API base URL, CORS origin, required environment variables, database reachability, generated Prisma client, and migration state. Never print secrets or authorization headers while debugging.
6. **Make the smallest complete fix.** Preserve established module boundaries, DTO validation, server-side membership/role checks, centralized money handling, and error conventions. Do not mask failures with fake data or silent fallback behavior.
7. **Add a regression test.** Test the behavior at the layer that failed and add a higher-level test when practical. Include denial/error cases for security-sensitive changes.
8. **Run verification and update docs.** Run the relevant tests, analyzer/type-check/lint, and migration checks. Update status and related architecture/API docs only for verified changes.

### Common symptoms

| Symptom | First checks |
|---|---|
| Backend exits during startup | Read the validation message; verify every required `backend/.env` key, types, key format, and `DATABASE_URL`. |
| Database connection or migration failure | Confirm PostgreSQL is running and reachable, database exists, URL/schema are correct, and Prisma client is generated. |
| Browser request blocked | Check the exact browser origin against `CORS_ORIGIN`, and confirm the API base URL and API process are reachable. |
| Login/session restore fails | Check API reachability and response status; follow `/auth/login`, secure storage, `/auth/me`, and refresh retry. Do not expose tokens in logs. |
| Protected API returns 401 | Check access-token attachment/expiry and refresh-token state; confirm the route is not mistakenly marked public. |
| Tenant request returns 403 | Confirm the route uses the intended `workspaceId`, the user has an active membership, and guard order is `WorkspaceGuard` before `RolesGuard`. |
| Tenant request returns 404 | Check whether the workspace/resource exists and is active; a missing resource can be intentional rather than an authorization failure. |
| UI redirects unexpectedly | Inspect `AuthController` and `WorkspaceController` states, then the redirect rules in `app/lib/core/router/app_router.dart`. |
| Money totals differ | Trace values through `Money` and Decimal fields; check for any newly introduced conversion to native `double`/`number`. |
| Flutter tests pass but live flow fails | Check the actual target device's network route to the backend, CORS for Web, API configuration, and database-backed service behavior. |

For database inspection during local development, use Prisma Studio only against a local, non-production database:

```powershell
cd backend
npx prisma studio
```

## Development phases

The six groups below regroup the fifteen detailed phases in [CLAUDE.md](CLAUDE.md); they do not remove or change scope.

```mermaid
flowchart LR
    P1["1. Foundation and core platform"] --> P2["2. Financial management"]
    P2 --> P3["3. Domain modules"]
    P3 --> P4["4. Engagement and automation"]
    P4 --> P5["5. Analytics and resilience"]
    P5 --> P6["6. Quality and release"]
```

Phases 1–5 are built and verified live against a real database (and, for the Flutter client, a real browser), and Phase 6's security/QA half is done too (a critical MFA-bypass bug found and fixed). What remains is Phase 6's production-release half — genuinely blocked on accounts only you can provide (hosting, a domain, Apple/Google developer accounts) rather than more code; see DEPLOYMENT.md "Blocked on external accounts". Read [PHASES.md](PHASES.md) for scope and [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) for phase-level evidence and open items within each phase.

## Project documentation

| Document | Purpose |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | System and component architecture |
| [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) | Verified implementation, tests, and blockers |
| [PHASES.md](PHASES.md) | Six-group delivery overview |
| [WORKFLOW.md](WORKFLOW.md) | Working agreements and development workflow |
| [DECISIONS.md](DECISIONS.md) | Recorded technical decisions |
| [REQUIREMENTS.md](REQUIREMENTS.md) / [ACCEPTANCE_CRITERIA.md](ACCEPTANCE_CRITERIA.md) | Requirements and definition of done |
| [FEATURES.md](FEATURES.md) | Feature inventory and current status |
| [DATA_MODEL.md](DATA_MODEL.md) / [DATABASE.md](DATABASE.md) | Data model and database guidance |
| [API_CONTRACTS.md](API_CONTRACTS.md) | API contract reference |
| [SECURITY.md](SECURITY.md) / [ROLES_PERMISSIONS.md](ROLES_PERMISSIONS.md) | Security and authorization |
| [TESTING_QA.md](TESTING_QA.md) | Testing approach |
| [DEPLOYMENT.md](DEPLOYMENT.md) | Deployment guidance |
| [DESIGN.md](DESIGN.md) / [UI_UX.md](UI_UX.md) | Visual system and user experience |
| [ACCOUNTING.md](ACCOUNTING.md), [GOAT_FARM.md](GOAT_FARM.md), [LAND_MANAGEMENT.md](LAND_MANAGEMENT.md) | Domain plans |
| [DOCUMENTS_MEDIA.md](DOCUMENTS_MEDIA.md), [NOTIFICATIONS.md](NOTIFICATIONS.md), [BACKUP_STORAGE.md](BACKUP_STORAGE.md) | Shared services plans |
| [AI_AUTOMATION.md](AI_AUTOMATION.md), [WHATSAPP_INTEGRATION.md](WHATSAPP_INTEGRATION.md), [INTEGRATIONS.md](INTEGRATIONS.md) | Automation and integration plans |
| [ADMIN_CONSOLE.md](ADMIN_CONSOLE.md), [TEMPLATES.md](TEMPLATES.md) | Platform capability plans |
| [OFFLINE_SYNC.md](OFFLINE_SYNC.md) | Offline write-outbox and sync — built and verified |

All repository documentation and code are maintained in English. The application is intended to support user-selectable English and Urdu; use implementation status to check the current level of localization and RTL support.
