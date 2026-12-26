# GEMINI.md — Gemini Lane Pointer

@AGENTS.md

## Gemini-specific notes

- **Your lane is design**: visual design, heroes, theme, graphics, brand art. Muse owns pipeline/QC/audit/deploy; do not deploy visual changes live — Shane gives the preview verdict first, Muse ships it.
- Account: use Shane's Google/Gemini Ultra identity (Long Beach Shane / Hughe Jastick). **Never `admin@xecution.org` for Gemini.**
- MCP servers (GitHub, Cloudflare API, Cloudflare Docs) are configured in `.gemini/settings.json` via `httpUrl` and authenticate by OAuth. Never paste tokens into config, never set `trust: true`.
- Context files loaded: `AGENTS.md` (the contract) + this file, via `context.fileName` in `.gemini/settings.json`.
- Hand off to Muse through `ops/handoffs/` per the protocol in `AGENTS.md`: verdict, exact files/assets, evidence grade, open gates.
- Depiction = delivered product. Design only what fulfillment can actually deliver as shown; flag any gap instead of shipping it.
