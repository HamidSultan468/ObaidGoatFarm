# UI/UX Principles

Complements [DESIGN.md](DESIGN.md) (visual system) with behavioral and structural UX guidance for this platform.

## Core principles

1. **Simple experience, enterprise-grade substance** (CLAUDE.md's final objective). A user managing a small goat farm and a user managing multiple business accounts should both find the interface approachable — complexity is handled through progressive disclosure (drill-down screens, scoped modules), not by hiding capability.
2. **Every control does something real.** No disabled-looking fake buttons, no silently-ignored taps. An unbuilt feature says so explicitly (see [DESIGN.md](DESIGN.md)'s honest-state pattern) rather than pretending to work.
3. **Numbers are never invented.** A zero state is shown as zero, not as a plausible-looking fake figure. This is a hard rule, not a style preference — see CLAUDE.md's prohibition on mock data in production modules.
4. **Financial actions are deliberate.** Posting a transaction, reversing an entry, or any other consequential financial action requires explicit confirmation and is never a single accidental tap away (this applies once Phase 05 is built).

## Navigation structure

- **Sidebar** (persistent on desktop/tablet widths): one entry per top-level module — Dashboard, Household Accounts, My Records, Goat Farm, Land Records, Inventory, Customers & Suppliers, Bank & Accounts, Reports & Analytics, AI Assistant, Notifications, Settings. Matches the approved reference design.
- **Top bar**: global search (not yet functional), notifications, account menu (profile, logout).
- On narrow (phone-width) viewports, the sidebar is expected to collapse into a bottom nav or drawer — not yet implemented or tested; current layout has only been verified at desktop width (Windows/web). This is a known gap, tracked in [FEATURES.md](FEATURES.md) (FR-4.7).

## Platform-specific considerations

- **Windows/Web**: primary development/testing targets right now (both runnable on the current dev machine). Mouse/keyboard-first interactions (hover states, right-click where relevant).
- **Android/iOS**: touch-first — tap targets, gesture navigation, platform-appropriate back behavior. Not yet tested on a device or emulator (Android SDK present but `cmdline-tools` missing; iOS needs macOS). Flagged as untested, not assumed to work.
- **Responsive breakpoints**: a single `LayoutBuilder`-based breakpoint (900px) currently distinguishes "wide" from "narrow" layouts in the dashboard. This will likely need refinement (tablet vs. phone vs. desktop, not just wide vs. narrow) as more screens are built.

## Localization & RTL

English is left-to-right; Urdu is right-to-left. Flutter's `Directionality` follows the active locale automatically once Urdu string resources exist (not yet written — see [FEATURES.md](FEATURES.md)). When Urdu is added, every screen needs a visual RTL pass, not just a translation pass — icon mirroring, text alignment, and reading-order assumptions in custom layouts (like the sidebar) all need checking.

## Accessibility

Not yet audited. Material 3's defaults (via `useMaterial3: true`) provide a reasonable baseline (contrast-aware color roles, standard touch target sizing), but no explicit accessibility pass (screen reader labels, focus order, contrast verification against the custom navy/KPI palette) has been done yet.

## 3D leather + gold surfaces and text roles
- Every Material surface gets the Chawli 3D look from the theme (`app/lib/core/theme/chawli_theme.dart`), not from screen code: cards, dialogs, bottom sheets, chips, menus, snack bars, tooltips and the FAB use `ChawliBevelBorder` (`chawli_surfaces.dart`) — a metallic gold gradient rim with a soft top catch-light — plus deep black shadows.
- Filled/Elevated buttons draw a raised gold gradient; Outlined buttons a raised leather gradient (`ChawliButtonBackgrounds`). While pressed, the gradient inverts, the catch-light disappears and the elevation drops, so every press is visible. Ripples, focus and TalkBack semantics are unchanged.
- Text roles: headings and dialog titles `goldHi`; `titleMedium`/`titleSmall` and key labels `cream`; body `text`; secondary (`bodySmall`, `labelSmall`, hints) `muted`; anything on a gold fill `onGold`. Never dark text on leather or white text on gold.
- Status colours only for status: `ChawliColors.ok` / `warn` / `fail` (all readable on leather). Income/expense charts use ok/fail, profit uses gold.
- Long values (e-mail, names) shrink to fit on one line and are forced left-to-right inside Urdu text; segmented-button labels scale down instead of clipping.

## One page pattern (every screen and tab)
Shared widgets in `app/lib/core/widgets/chawli_page.dart`; screens use these instead of their own headers, empty boxes or tab bars.
- **Header** `ChawliPageHeader`: metallic gold title (`chawliPageTitleStyle`, a semantic heading), one muted subtitle line, then the page's actions in a wrapping row. Primary action first as a gold `FilledButton`; secondary actions as leather `OutlinedButton`s. Detail screens (animal, contact, parcel) use the same title style; they have no header back arrow: the shell's Back / Forward buttons and the system Back return (see Back navigation).
- **Section headings** `ChawliSectionTitle` / `chawliSectionTitleStyle` (goldHi, w700). Inside a row with an icon the text is always `Expanded`, so long English or Urdu titles wrap instead of overflowing.
- **Lists** `ChawliListPanel`: rows sit in one raised leather card, top-aligned and only as tall as its rows (`shrinkWrap`); system insets are removed so no empty band appears at the top.
- **Empty states** `ChawliEmptyState`: 3D gold icon + cream sentence (+ optional next-step button) in a raised panel, top-aligned under the controls like a filled list. In short spaces it becomes a compact one-row panel so it is never cut off.
- **Tabs** `ChawliTabStrip`: themed tab labels, the selected one on the raised gold pill (`ChawliTabIndicator`). Tabs wrap onto a second line instead of scrolling off the edge, so no tab is ever clipped (long Urdu labels, 360 dp phones). It drives the screen's `TabController`, so tab taps and `TabBarView` swipes stay in sync.
- **Chips and segmented controls**: selected = gold gradient with dark text, unselected = leather with cream text (`ChawliButtonBackgrounds.segment`, chip theme).
- **Form fields**: the label is short ("Crop name"); an example goes in the hint ("e.g. Wheat"), because labels are one line and an embedded example gets cut off.
- **Server messages**: fixed English sentences from the server are mapped to app strings by their stable key (e.g. WhatsApp health checks), so Urdu mode shows Urdu; dynamic technical details (phone numbers, timestamps, token errors) are shown as sent, left-to-right.

## Back navigation and vertical Settings (2026-12-09 — DECISIONS.md D072)
- **Back / Forward buttons (D073, replaces D072's "no arrow buttons").** One pair for the whole app, drawn by the shell (`history_buttons.dart`), never per screen. Phone: a slim strip just above the bottom navigation on every page, Home included — labelled leather buttons, Back at the start and Forward at the end (the phone top bar has no room, Home's header is the measured reference design, and the bottom is within thumb reach); the strip steps aside while the keyboard is open. Desktop: two icon-only buttons with tooltips at the start of the top bar.
- **Dimmed, never hidden.** A direction with no page is disabled at 42 % opacity with no shadow; it keeps its size and place, so nothing shifts when it becomes available. Screen readers hear "Back" / "Forward" and the disabled state.
- **Reading direction.** The arrows and the order follow the language: in Urdu Back sits on the right and points right, Forward on the left and points left.
- **History with a cursor.** `NavHistory` (`app/lib/core/router/nav_history.dart`) keeps the pages opened since Home and a cursor on the page on screen, like a browser: Back moves the cursor back (or up to the parent page when there is nothing before), Forward moves it forward again; opening another page drops the Forward pages. Opening Home from a tab starts fresh; Back is not available on Home and the system Back leaves the app there. A step to the neighbouring page, or the router closing a detail page, keeps the other direction. The system Back, Alt+Left / Alt+Right and the mouse back / forward buttons use the same history; an open drawer closes first.
- **Top bar never overflows.** A narrow desktop window (top bar under 1080 dp inside) gets the search icon and the icon-only controls; the end-side controls shrink together only as a last resort (very narrow screen, large system text).
- **Settings is strictly vertical.** One column of grouped cards (You / Look / Layout / Workspace and security / Administration), max 760 dp wide, each row opening its own page. No tabs, no horizontal carousels, no chevrons. Section cards use `SettingsCard` / `SettingsChoiceTile` (radio rows with 48 dp targets).
- **Move only on purpose.** Tabs and Home tiles move only when "Rearrange tabs by touch" is switched on (long-press, then drag); otherwise the handles show a lock, so a scroll never rearranges anything by accident.
- **Home tiles keep their size.** Tiles are packed into rows of 6 units (Small 2, Medium 3, Large 6); a Small tile alone in a row stays small instead of stretching.

## Home on real data and the menu (2026-12-10 — DECISIONS.md D083)
- Every Home card has four honest states: data, loading, error with "tap to retry", and empty with the next step ("No new notifications", "No location set / Set it in Settings", "No bank accounts yet"). No card shows an invented number.
- The Weather card is removed (not greyed) when its switch is off; the Tips and Shortcut cards widen to fill the row.
- Bank rows show the account name, the last 4 digits as "•••• 1234" inside a left-to-right isolate (so Urdu does not reorder it) and the real balance; amounts scale down rather than truncate.
- Dialog bodies that hold form fields scroll, so a short phone with the keyboard open never overflows.
- The side menu has no hidden pages: Dashboard, Old Dashboard, Goat Farm, Milk Records, Agriculture, ..., Reports & Analytics, Saved Reports.
