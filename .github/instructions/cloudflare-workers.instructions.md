---
applyTo: "**/*.ts,**/*.js,**/*.mjs,wrangler.toml,wrangler.jsonc,wrangler.json"
description: Cloudflare Workers/Pages/D1/KV/R2 engineering rules for Xecution
---

# Cloudflare Workers rules

- Read `AGENTS.md` first; its gates (spend/publish/DNS/secrets) bind every change.
- Bindings are least-privilege: only the D1/KV/R2/Queue/DO bindings the code actually uses. Secrets via `wrangler secret` / Codespaces user secrets — names in config, values never in repo.
- NEVER PATCH Pages `deployment_configs` from a read-back; it blanks secrets. Targeted API fields or re-supply secrets from secure storage.
- Workers runtime is not Node: no `fs`, no long-lived in-memory state across requests, respect CPU/subrequest limits, use `ctx.waitUntil` for post-response work.
- D1: parameterized queries only, migrations in `migrations/` numbered and forward-only. KV is eventually consistent — never use it for locks/balances. R2: presigned URLs short-lived, bucket private by default.
- Every route: input validation, auth check before data access, structured error JSON (no stack traces/secrets to clients), cache headers deliberate.
- Local proof before ship: `wrangler dev` smoke + `wrangler deploy --dry-run`; production deploy is Shane's gate.
- Phone-width (390px) integrity for any HTML served; depiction = delivered product.
