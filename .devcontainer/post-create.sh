#!/usr/bin/env bash
# Xecution post-create: idempotent, $0, no secret values ever printed.
set -euo pipefail

log() { printf '[xecution] %s\n' "$*"; }

# --- Wrangler (Cloudflare Workers/Pages/D1/KV/R2) ---
if command -v wrangler >/dev/null 2>&1; then
  log "wrangler present: $(wrangler --version 2>/dev/null | head -n1 || echo unknown)"
else
  log "installing wrangler (global npm)..."
  npm install -g wrangler
fi

# --- Gemini CLI ---
if command -v gemini >/dev/null 2>&1; then
  log "gemini present: $(gemini --version 2>/dev/null | head -n1 || echo unknown)"
else
  log "installing @google/gemini-cli (global npm)..."
  npm install -g @google/gemini-cli
fi

# --- Git credential helper via gh (guarded; Codespaces pre-auths gh) ---
if command -v gh >/dev/null 2>&1; then
  if gh auth status >/dev/null 2>&1; then
    gh auth setup-git >/dev/null 2>&1 || log "WARN: gh auth setup-git failed (non-fatal)"
    log "gh authenticated; git credential helper configured"
  else
    log "WARN: gh not authenticated yet — run: gh auth login"
  fi
else
  log "WARN: gh CLI missing (devcontainer feature should provide it)"
fi

# --- Project dependencies (only if a lockfile/package.json exists) ---
if [ -f package-lock.json ]; then
  log "package-lock.json found; running npm ci (ignore-scripts off by default policy: review if it fails)"
  npm ci || log "WARN: npm ci failed — run manually and read the error"
elif [ -f package.json ]; then
  log "package.json without lockfile; skipping install (run npm install deliberately)"
fi

if [ -f requirements.txt ]; then
  log "requirements.txt found; NOT auto-installing Python deps (deliberate, review first)"
fi

# --- Doctor summary (names only for secrets, never values) ---
log "doctor summary:"
for tool in node npm python3 gh wrangler gemini git; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '  PASS %-8s %s\n' "$tool" "$("$tool" --version 2>/dev/null | head -n1 || echo present)"
  else
    printf '  WARN %-8s missing\n' "$tool"
  fi
done
for name in CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID GEMINI_API_KEY; do
  if [ -n "${!name:-}" ]; then
    printf '  PASS secret %-24s present (value hidden)\n' "$name"
  else
    printf '  WARN secret %-24s absent — set as Codespaces user secret\n' "$name"
  fi
done
log "done. Next: wrangler whoami (after secrets) | gemini (OAuth/key) | bash scripts/doctor.sh if copied in"
