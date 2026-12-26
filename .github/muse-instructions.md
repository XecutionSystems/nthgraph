# Copilot Instructions — Xecution

Read and follow [`AGENTS.md`](../AGENTS.md) at the repo root. It is the shared operating contract for Muse, Gemini, and Copilot: roles (Gemini designs, Muse pipeline/QC/deploy, Copilot in-editor assist), Shane's hard gates (no spend/publish/first-contact/identity/DNS without his exact go), secrets law (names only, never values in code or chat), the E0–E5 evidence ladder, and deploy/QC rules.

Copilot-specific reminders:

- Suggest surgical diffs; never rewrite working logic for style.
- Never emit real-looking secrets, tokens, or credentials in code, comments, or commit messages — use environment variable names.
- Flag gate-touching changes (deploys, billing, external messages, DNS) instead of completing them silently.
