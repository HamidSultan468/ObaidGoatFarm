# WhatsApp Integration (Phase 11, WhatsApp half)

**Status: built (2026-11-04); not yet connected to a real WhatsApp Business number.**

## The non-negotiable rule

A WhatsApp message becomes a **draft**; nothing is saved until someone approves it in the app — no exceptions.

## What exists

- **Official WhatsApp Business Cloud API** (`backend/src/modules/whatsapp/`). Settings → WhatsApp (owner/admin): Phone number ID, business phone, access token and app secret (stored encrypted). The app shows the webhook URL and verify token to enter in Meta's dashboard.
- **Webhook** `POST /whatsapp/webhook`: processed only with a valid `X-Hub-Signature-256` (HMAC-SHA256 of the raw body with the app secret). `GET` answers Meta's verification handshake. Retried deliveries are processed once.
- **Linking:** a member enters their number in Settings → WhatsApp and gets a 6-digit code; sending `LINK 123456` from that phone links it (code hashed, 15 minutes, 5 attempts). Unlinked numbers are told how to link and nothing else happens.
- **Commands (2026-12-09, `whatsapp.intents.ts`):** every message is parsed by deterministic rules (English, Roman Urdu, Urdu script) into one intent:
  - **Question → read-only answer** (`whatsapp.queries.ts`): feed (`chara`), bank transactions, cash/bank balance, herd, milk, expenses, income, tasks — for today, yesterday, the last 7 days or this month (Pakistan time). Money questions need a finance role (OWNER/ADMIN/MANAGER/ACCOUNTANT). Feed: there is no daily feed-use log, so the answer is money spent on feed (expense lines whose account or memo names feed) plus the feed stock in Inventory, and says so.
  - **Statement → AI draft** (unchanged): saved only after approval in the app; the member must be a record writer.
  - **Delete / reverse / send money → refused** with a reason; these are done only in the app, where they ask for confirmation.
  - The reply language follows the sender (English, Roman Urdu or Urdu).
- **Voice notes:** downloaded from Meta, transcribed by an OpenAI-compatible speech-to-text endpoint (`STT_API_KEY`, `STT_API_URL`, `STT_MODEL` env vars), then handled exactly like typed text; the reply starts with "🎤 Heard: …". With no `STT_API_KEY` the sender is asked to type.
- **Photos / PDFs:** filed by caption into the existing documents folders — an animal tag ("G-12") → that goat's documents; a land parcel's name → that parcel's documents; otherwise General documents. A caption with "receipt"/"raseed" also makes an expense draft from the image.
- **Connection check:** `GET /workspaces/:id/whatsapp/health` (OWNER/ADMIN) checks configuration, the on/off switch, Meta reachability and the token (a live phone-number lookup), webhook traffic in the last 7 days, the last reply, AI setup, your own link and voice. Overall: CONNECTED, DEGRADED or DISCONNECTED. Shown on the app's WhatsApp screen with a Test connection button.
- **Try a command in the app:** `POST /workspaces/:id/whatsapp/command {text}` runs the same pipeline for the signed-in member (typed or spoken into the phone's microphone). Phrases like "goat farm kholo" or "scan karo" open screens directly in the app.
- **Logs:** every inbound and outbound message with status and error.

## To go live (owner's accounts)

1. A Meta Business account with a WhatsApp Business number and an app (Meta for Developers → WhatsApp).
2. A public HTTPS address for this server (the webhook URL).
3. Enter the details in Settings → WhatsApp, paste the webhook URL and verify token into Meta, subscribe to `messages`.
4. An AI key in Settings → AI assistant (messages are turned into drafts by AI).

## Not yet built

- Approving drafts by replying on WhatsApp (approval is in the app by design).
- A daily feed-consumption log (would need a new table — a database change, not made).
- Live verification against Meta: needs the owner's WhatsApp Business number, a public HTTPS webhook URL and, for voice, an STT key.
