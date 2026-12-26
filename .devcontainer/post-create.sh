#!/usr/bin/env bash
# Xecution post-create v2 ELITE: idempotent, $0, no secret values ever printed.
# Optional installs are non-fatal (no -e): one dead registry must not kill the cockpit.
set -uo pipefail

log() { printf '[xecution] %s\n' "$*"; }
warn() { printf '[xecution] WARN: %s\n' "$*"; }

# --- Global npm CLIs (install only if missing, each guarded) ---
# cmd|package|label
NPM_CLIS=(
  "wrangler|wrangler|Wrangler (Cloudflare Workers/Pages/D1/KV/R2)"
  "gemini|@google/gemini-cli|Gemini CLI (design lane; sign in Long Beach Shane / Hughe Jastick, never admin@xecution.org)"
  "claude|@anthropic-ai/claude-code|Claude Code (needs ANTHROPIC_API_KEY secret or OAuth — Shane gate)"
  "codex|@openai/codex|Codex CLI (needs OPENAI_API_KEY secret or OAuth — Shane gate)"
  "opencode|@opencode/cli|OpenCode v2 CLI — Google AI Ultra pilot lane (auth is Shane gate; see docs/GOOGLE-AI-ULTRA.md)"
)
for entry in "${NPM_CLIS[@]}"; do
  cmd="${entry%%|*}"; rest="${entry#*|}"; pkg="${rest%%|*}"; label="${rest#*|}"
  if command -v "$cmd" >/dev/null 2>&1; then
    log "$cmd present: $("$cmd" --version 2>/dev/null | head -n1 || echo unknown)"
  else
    log "installing $pkg ($label)..."
    npm install -g "$pkg" >/dev/null 2>&1 || warn "npm install -g $pkg failed (non-fatal; retry manually)"
  fi
done

# --- OpenCode must be v2 (@opencode/cli). v1 (opencode-ai) has NO Google AI Ultra option. ---
if command -v opencode >/dev/null 2>&1; then
  oc_ver="$(opencode --version 2>/dev/null | head -n1)"
  oc_major="$(printf '%s' "$oc_ver" | grep -oE '[0-9]+' | head -n1)"
  if [ "${oc_major:-0}" -ge 2 ] 2>/dev/null; then
    log "opencode v2 verified: $oc_ver"
    log "Google AI Ultra pilot next step (Shane runs it, no auto-login): opencode auth login google-ai-plan"
    log "  personal @gmail Ultra only (longbeachshane@gmail.com / Hughe Jastick), never admin@xecution.org"
    log "  CAVEAT: unpaid-terms — Google logs prompts/code/tool calls/responses incl. human review;"
    log "  commercial code is directed to a paid Gemini API key. See docs/GOOGLE-AI-ULTRA.md"
  else
    warn "opencode is v1 ($oc_ver) — NO Google AI Ultra option. Fix: npm install -g @opencode/cli"
  fi
else
  warn "opencode missing — install: npm install -g @opencode/cli (v2; v1 opencode-ai has no Ultra lane)"
fi

# --- Python user CLIs via pip --user (guarded, non-fatal) ---
# cmd|package
PY_CLIS=(
  "aider|aider-chat"
  "semgrep|semgrep"
  "ruff|ruff"
  "uv|uv"
)
for entry in "${PY_CLIS[@]}"; do
  cmd="${entry%%|*}"; pkg="${entry#*|}"
  if command -v "$cmd" >/dev/null 2>&1; then
    log "$cmd present: $("$cmd" --version 2>/dev/null | head -n1 || echo unknown)"
  elif command -v pip3 >/dev/null 2>&1; then
    log "installing $pkg (pip --user)..."
    pip3 install --user --quiet "$pkg" >/dev/null 2>&1 || warn "pip install $pkg failed (non-fatal)"
  else
    warn "pip3 missing; skipped $pkg"
  fi
done
# pip --user bin dir on PATH for this shell + future shells (idempotent)
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
if [ -f "$HOME/.bashrc" ] && ! grep -q 'xecution-pip-user-bin' "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# xecution-pip-user-bin\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.bashrc" || warn "could not append PATH to ~/.bashrc (non-fatal)"
fi

# --- Git credential helper via gh (guarded; Codespaces pre-auths gh) ---
if command -v gh >/dev/null 2>&1; then
  if gh auth status >/dev/null 2>&1; then
    gh auth setup-git >/dev/null 2>&1 || warn "gh auth setup-git failed (non-fatal)"
    log "gh authenticated; git credential helper configured"
  else
    warn "gh not authenticated yet — run: gh auth login"
  fi
else
  warn "gh CLI missing (devcontainer feature should provide it)"
fi

# --- Project dependencies (only if a lockfile exists) ---
if [ -f package-lock.json ]; then
  log "package-lock.json found; running npm ci"
  npm ci || warn "npm ci failed — run manually and read the error"
elif [ -f package.json ]; then
  log "package.json without lockfile; skipping install (run npm install deliberately)"
fi
if [ -f requirements.txt ]; then
  log "requirements.txt found; NOT auto-installing Python deps (deliberate, review first)"
fi

# --- kubectl + helm (guarded; devcontainer feature failed build Dec 25, recovery mode) ---
if ! command -v kubectl >/dev/null 2>&1; then
  KVER="$(curl -fsSL https://dl.k8s.io/release/stable.txt 2>/dev/null || echo v1.31.0)"
  curl -fsSLo /tmp/kubectl "https://dl.k8s.io/release/${KVER}/bin/linux/amd64/kubectl" 2>/dev/null \
    && sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl \
    && log "kubectl installed ${KVER}" || warn "kubectl install failed (non-fatal)"
fi
if ! command -v helm >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 2>/dev/null | bash >/dev/null 2>&1 \
    && log "helm installed" || warn "helm install failed (non-fatal)"
fi

# --- Versions table (names only for secrets, never values) ---
log "versions:"
for tool in node npm python3 gh git docker terraform aws kubectl helm wrangler gemini claude codex opencode aider semgrep ruff uv; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '  PASS %-10s %s\n' "$tool" "$("$tool" --version 2>/dev/null | head -n1 || echo present)"
  else
    printf '  WARN %-10s missing\n' "$tool"
  fi
done
for name in CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID GEMINI_API_KEY ANTHROPIC_API_KEY OPENAI_API_KEY CONTEXT7_API_KEY; do
  if [ -n "${!name:-}" ]; then
    printf '  PASS secret %-24s present (value hidden)\n' "$name"
  else
    printf '  WARN secret %-24s absent — set as Codespaces user secret (Shane gate)\n' "$name"
  fi
done

# --- Doctor (final verdict; non-fatal here so creation never hard-fails on WARN) ---
if [ -f scripts/xecution-doctor.sh ]; then
  log "running doctor:"
  bash scripts/xecution-doctor.sh . || warn "doctor reported FAIL — read output above"
fi
log "done. Next: wrangler whoami (after secrets) | gemini | claude | codex | doctor task in VS Code"
