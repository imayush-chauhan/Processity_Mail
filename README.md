# Processity Mail — Flutter Web Frontend

AI-powered mail client where the **assistant drives the UI**. Type "send an email to X" and the
compose form **visibly fills**; "show last week's emails" **updates the inbox**; "reply to this"
**pre-fills a reply** for the open email. Not a chatbot — a co-pilot for your inbox.

This is the **frontend**. It talks to the **backend** (FastAPI + Gmail + Claude) at
`~/apiProjects/processity_mail_api`, which holds the Gmail OAuth token and turns natural language
into UI actions. See that repo's README for backend setup.

## Architecture

```
Flutter web (this repo)                    FastAPI backend            Gmail / Claude
  ui/            views + assistant panel      /mail/*   (proxy)  ◄──►  Gmail API
  state/         AppState (single store)      /assistant/chat   ◄──►  Claude tool-calling
    action_executor  applies actions ◄──────  {reply, actions[], data}
  services/      api_client + SSE             /realtime/stream  (SSE)  history poll
```

The assistant is **server-side**; the frontend is a **thin UI executor**. `ActionExecutor`
([lib/state/action_executor.dart](lib/state/action_executor.dart)) maps each backend action
(`navigate`, `fill_compose`, `send_email`, `show_emails`, `open_email`, `prefill_reply`) onto
`AppState` mutations. `AppState.uiContext()` sends the current view / open email / active filters
with every message, so the assistant is **context-aware**.

### Key files
| File | Role |
|------|------|
| [lib/state/app_state.dart](lib/state/app_state.dart) | Single source of truth (lists, compose, chat, filters, theme, SSE) |
| [lib/state/action_executor.dart](lib/state/action_executor.dart) | Backend actions → UI mutations (the core) |
| [lib/services/api_client.dart](lib/services/api_client.dart) | Typed wrappers over the backend |
| [lib/services/sse_client.dart](lib/services/sse_client.dart) | Real-time stream (EventSource on web) |
| [lib/ui/assistant_panel.dart](lib/ui/assistant_panel.dart) | Chat + rich email preview cards |
| [lib/ui/compose_view.dart](lib/ui/compose_view.dart) | Compose + human-in-the-loop send banner |

## Run

**1. Start the backend** (separate repo, port 10000) — see its README for Google OAuth + Anthropic keys:
```bash
cd ~/apiProjects/processity_mail_api && source .venv/bin/activate
uvicorn main:app --reload --port 10000
```

**2. Run this app** on port 8080 (matches the backend's OAuth redirect `FRONTEND_URL`):
```bash
flutter pub get
flutter run -d chrome --web-port 8080
# custom backend URL: --dart-define=BACKEND_URL=http://localhost:10000
```

Click **Connect Gmail** once, complete Google consent, and you're in. Then try the assistant:
- *"Send an email to john@example.com with subject 'Meeting Tomorrow' and body 'Let's meet at 3pm'"*
- *"Show only unread emails from this week"*
- *"Open the latest email from David"* → then *"Reply to this"*

## Features vs. the rubric
- **Mail client**: Inbox, Sent, Email detail (click to read), Compose & send. ✅
- **Assistant controls the UI**: compose fields fill visibly, inbox filters, emails open, replies pre-fill. ✅ (critical)
- **Filters**: keyword / sender / date range / unread — via UI controls *and* the assistant (one code path). ✅
- **Real-time**: SSE stream prepends new mail with no refresh. ✅
- **Context-aware**: "reply to this" resolves the open email. ✅
- **Bonuses**: human-in-the-loop send confirm, rich email cards in the panel, dark mode toggle, tests. ✅

## What I'd improve with more time
Streaming assistant replies, per-email filter-chip removal, thread/conversation view, optimistic
send with retry, and a deployed demo.

## Tests
```bash
flutter test
```
Covers the `ActionExecutor` action→state mapping and an `EmailTile` widget render.
