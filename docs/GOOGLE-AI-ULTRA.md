# Google AI Ultra in OpenCode v2 — setup (pilot thru Jan 9, 2027)

Shane directive Dec 25, 2026: "Set this up." This doc is the exact, honest setup for the
Google AI Ultra pilot lane in OpenCode v2 — codespace, Termux, and local.

> **Terms caveat first, because it decides what code goes through this lane.**
> The pilot runs under Google's **Unpaid Services terms**: Google logs prompts, code,
> tool calls, and responses, including possible human review. Google directs commercial
> code to a paid Gemini API key. **Default: non-sensitive / public code only** on the
> Ultra lane until Shane decides otherwise. Private flagship/commercial code,
> secrets-adjacent work, and client material stay on the paid-key lane
> (`GEMINI_API_KEY` Codespaces secret + Gemini CLI) or other agents.

## Facts

- **Pilot window:** through **Jan 9, 2027**. Separate monthly allowance from other Google AI usage.
- **Eligible accounts:** personal @gmail Google AI Ultra only — Long Beach Shane
  (`longbeachshane@gmail.com`) or Hughe Jastick. **Never `admin@xecution.org`.**
- **Client:** OpenCode **v2** = npm package **`@opencode/cli`**.
  v1 (`opencode-ai`) has **no** Ultra option — if `opencode --version` starts with `1`,
  you have the wrong package.
- **Models:** `gemini-4-neon`, `gemini-4-carbon`, `gemini-4-hydrogen`,
  `gemini-3.5-flash-lite`, `gemini-flash-lite-latest`.
  Routing: Hydrogen / Flash-Lite = routine edits/search/boilerplate;
  Neon / Carbon = hard architecture/debugging/review.
- **Credential:** machine-bound. Each codespace/machine connects separately;
  a rebuilt codespace needs a fresh connect. Nothing to commit, nothing to share.
- **Consent:** must show the **OpenCode name/logo**; scopes are inference-only:
  `openid`, `email`, `profile`, `generative-language.peruserquota`.
  Anything else on the consent screen = stop, do not approve.
- **Docs:** https://opencode.ai/docs/providers

## Install / verify (all surfaces)

```bash
npm install -g @opencode/cli
opencode --version        # must start with 2
```

In the cockpit codespace, post-create already installs `@opencode/cli` and verifies
major version ≥2 (loud WARN + fix command if v1 sneaks in). Doctor checks it too:

```bash
bash scripts/xecution-doctor.sh .
```

## Connect

Either form:

```bash
opencode auth login google-ai-plan
```

or inside an OpenCode session: `/connect` → **Google AI Ultra plan** →
**Sign in with Google (AI Ultra)**.

Sign in with the personal @gmail Ultra account. Check the consent screen
(OpenCode name/logo, inference-only scopes) before approving.

### Codespace callback (the one fiddly step)

The OAuth callback listens on `127.0.0.1` at a **random port** inside the codespace,
but your browser is on your phone — the redirect can't reach it directly. Two ways:

1. **Port forwarding:** when VS Code shows a forwarded-port prompt for the callback
   port, accept it (keep visibility **private**), then complete sign-in in the
   browser tab that opens; the redirect lands through the forwarded port.
2. **Paste-back:** if the browser ends on a `127.0.0.1:<port>` URL that won't load,
   copy that full callback URL (or the code it carries) and paste it into the
   terminal prompt OpenCode is waiting on.

Either way, never paste the callback URL/code into chat, issues, or the repo —
it goes only into the waiting terminal on that machine.

### Termux

```bash
pkg install nodejs-lts
npm install -g @opencode/cli
opencode --version        # 2.x
opencode auth login google-ai-plan
```

Termux runs on the phone itself, so the `127.0.0.1` callback usually resolves
locally after browser sign-in; if it doesn't, use the paste-back step above.
Aliases from dotfiles work here too: `oc`, `oc-ultra`.

### Local machine

Same three commands as Termux (Node 18+ assumed). Callback resolves on localhost
normally; no forwarding needed.

## Verify readback (do not skip)

1. `opencode --version` → starts with `2`.
2. Start `opencode`, run `/models` → Ultra models listed
   (`gemini-4-neon/carbon/hydrogen`, `gemini-3.5-flash-lite`, `gemini-flash-lite-latest`).
3. Pick `gemini-4-hydrogen` (cheap lane) and ask a trivial question in a
   non-sensitive/public repo; confirm a response streams back.
4. `bash scripts/xecution-doctor.sh .` → opencode v2 PASS line.
   (Doctor intentionally does not claim auth state — no verified safe CLI query;
   `/models` in-session is the auth proof.)

## Disconnect / revoke

- In OpenCode: `/connect` and disconnect the Google AI Ultra provider, or remove
  the stored credential via OpenCode's auth management on that machine.
- In Google Account → Security → Third-party access: revoke OpenCode's access.
- Deleting/rebuilding a codespace destroys its machine-bound credential with it.
- Pilot end (Jan 9, 2027): lane stops; fall back to Gemini CLI + paid
  `GEMINI_API_KEY`, or whatever Google replaces the pilot with. Re-verify then,
  don't assume extension.

## Rules that don't change

- One writer per branch; Ultra lane obeys `AGENTS.md` like every agent.
- OAuth is a Shane click; agents never auto-login, never handle codes/passwords.
- No secret values in chat, repo, logs, or this doc — ever.
- Non-sensitive/public code only on this lane until Shane widens it explicitly.
