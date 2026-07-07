# CLAUDE.md — Processity AI Mail App

## Project Map / Shortcuts

This task spans two repositories. Use these aliases:

| Alias | Path | Stack |
|-------|------|-------|
| **frontend** / **app** (this repo) | `~/StudioProjects/processity_mail` | Flutter (web) |
| **backend** | `~/apiProjects/processity_mail_api` | Python FastAPI + Gmail API + Claude |

> When the user says **"backend"**, they mean the FastAPI project at
> `/Users/ayushchauhan/apiProjects/processity_mail_api`.

## What this is

An AI-powered mail web app (Processity hiring task) where the assistant **controls the UI**
via natural language — composing emails (fields visibly fill), filtering the inbox, opening
emails, and pre-filling replies. Not a chatbot: the assistant paints the UI.

- **Mail provider:** Gmail API (Google OAuth 2.0).
- **Assistant:** Claude native tool-use — the backend turns natural language into a list of
  UI actions (`open_compose`, `fill_compose`, `search_emails`, `filter_inbox`, `open_email`,
  `reply_email`, `send_email`) that the Flutter `ActionExecutor` applies.
- **Real-time:** SSE stream fed by a Gmail History-API poller (no manual refresh).

## Run

- **Backend:** `cd ~/apiProjects/processity_mail_api && uvicorn main:app --reload --port 10000`
  (see that repo's README for Google Cloud OAuth + env setup). Swagger at `/docs`.
- **Frontend:** `cd ~/StudioProjects/processity_mail && flutter run -d chrome --web-port 8080`
  (port 8080 matches the backend's OAuth redirect `FRONTEND_URL`).

## Architecture separation

Gmail (mail service) ↔ FastAPI backend (mail proxy + Claude tool-calling + SSE) ↔ Flutter
web (UI that executes the assistant's actions). Keep these boundaries clean.
