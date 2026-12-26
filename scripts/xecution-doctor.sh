#!/usr/bin/env bash
# Xecution doctor v2 ELITE — environment check. Secret NAMES only, never values.
# Exit 0 = no FAIL (WARNs allowed). Exit 1 = at least one FAIL.
# Usage: bash scripts/xecution-doctor.sh [repo-root]   (default: current directory)
set -uo pipefail

ROOT="${1:-$PWD}"
PASS=0; WARN=0; FAIL=0

pass() { printf 'PASS %s\n' "$*"; PASS=$((PASS+1)); }
warn() { printf 'WARN %s\n' "$*"; WARN=$((WARN+1)); }
fail() { printf 'FAIL %s\n' "$*"; FAIL=$((FAIL+1)); }

echo "== Xecution doctor v2 =="
echo "root: $ROOT"
echo "-- required tools --"
for tool in node npm python3 gh git; do
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool $("$tool" --version 2>/dev/null | head -n1)"
  else
    fail "$tool missing (required)"
  fi
done
echo "-- elite tools (WARN if missing; post-create installs) --"
for tool in wrangler gemini claude codex aider semgrep ruff uv docker terraform aws kubectl helm; do
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool $("$tool" --version 2>/dev/null | head -n1)"
  else
    warn "$tool missing (post-create/feature installs it; non-fatal)"
  fi
done

echo "-- OpenCode v2 / Google AI Ultra pilot (thru Jan 9 2027) --"
if command -v opencode >/dev/null 2>&1; then
  oc_ver="$(opencode --version 2>/dev/null | head -n1)"
  oc_major="$(printf '%s' "$oc_ver" | grep -oE '[0-9]+' | head -n1)"
  if [ "${oc_major:-0}" -ge 2 ] 2>/dev/null; then
    pass "opencode v2: $oc_ver (@opencode/cli — Ultra lane available)"
  else
    fail "opencode v1: $oc_ver — NO Google AI Ultra option. Fix: npm install -g @opencode/cli"
  fi
else
  warn "opencode missing — install v2: npm install -g @opencode/cli (v1 opencode-ai has no Ultra lane)"
fi
# Ultra readiness: no verified safe CLI query for provider state, so no fake check.
echo "  Ultra connect (Shane, personal @gmail Ultra only, never admin@xecution.org):"
echo "    opencode auth login google-ai-plan   # or in-session: /connect > Google AI Ultra plan"
echo "    verify in-session with /models (gemini-4-neon/carbon/hydrogen, gemini-3.5-flash-lite)"
echo "  CAVEAT unpaid-terms: Google logs prompts/code/tool calls/responses incl. human review;"
echo "  commercial code -> paid Gemini API key. Default: non-sensitive/public code only. docs/GOOGLE-AI-ULTRA.md"

echo "-- secret names (values never shown) --"
for name in CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID GEMINI_API_KEY ANTHROPIC_API_KEY OPENAI_API_KEY CONTEXT7_API_KEY; do
  if [ -n "${!name:-}" ]; then
    pass "secret $name present (value hidden)"
  else
    warn "secret $name absent — set as Codespaces user secret in GitHub Settings (Shane gate)"
  fi
done

echo "-- MCP / config files parse --"
check_json() {
  local f="$1"
  if [ ! -f "$f" ]; then
    warn "missing: $f"
    return
  fi
  if command -v python3 >/dev/null 2>&1; then
    if python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$f" 2>/dev/null; then
      pass "json ok: $f"
    else
      fail "json INVALID: $f"
    fi
  else
    warn "python3 missing; cannot validate $f"
  fi
}
check_json "$ROOT/.vscode/mcp.json"
check_json "$ROOT/.gemini/settings.json"
check_json "$ROOT/.devcontainer/devcontainer.json"
check_json "$ROOT/.vscode/settings.json"
check_json "$ROOT/.vscode/extensions.json"
check_json "$ROOT/.vscode/tasks.json"
check_json "$ROOT/.vscode/launch.json"

echo "-- extension roster --"
if [ -f "$ROOT/.vscode/extensions.json" ] && command -v python3 >/dev/null 2>&1; then
  python3 - "$ROOT/.vscode/extensions.json" <<'PY' || warn "could not read extensions"
import json, sys
recs = json.load(open(sys.argv[1])).get("recommendations", [])
print(f"  recommended extensions: {len(recs)}")
if "Google.geminicodeassist" in recs:
    print("  WARN dead extension Google.geminicodeassist still recommended (individual tier ended 2026-06-18)")
PY
fi
if command -v code >/dev/null 2>&1; then
  count="$(code --list-extensions 2>/dev/null | wc -l | tr -d ' ')"
  if [ "${count:-0}" -gt 0 ] 2>/dev/null; then
    pass "code CLI installed extensions: $count"
  else
    warn "code CLI present but 0 extensions listed (web codespace may not expose them)"
  fi
else
  warn "code CLI not on PATH (normal outside VS Code terminal)"
fi

echo "-- MCP endpoints configured (names/urls from config, no auth check) --"
if [ -f "$ROOT/.vscode/mcp.json" ] && command -v python3 >/dev/null 2>&1; then
  python3 - "$ROOT/.vscode/mcp.json" <<'PY' || warn "could not read mcp servers"
import json, sys
d = json.load(open(sys.argv[1]))
for name, cfg in sorted(d.get("servers", {}).items()):
    print(f"  {name}: {cfg.get('url','?')}")
PY
fi

echo "-- forwarded ports free? (8787 wrangler, 5173 vite, 3000 node) --"
for port in 8787 5173 3000; do
  if command -v ss >/dev/null 2>&1; then
    if ss -tln 2>/dev/null | grep -q ":$port "; then
      warn "port $port already in use (dev server running?)"
    else
      pass "port $port free"
    fi
  elif command -v python3 >/dev/null 2>&1; then
    if python3 -c "import socket,sys; s=socket.socket(); sys.exit(0 if s.connect_ex(('127.0.0.1',$port))!=0 else 1)"; then
      pass "port $port free"
    else
      warn "port $port already in use (dev server running?)"
    fi
  else
    warn "no ss/python3; cannot check port $port"
  fi
done

echo "-- summary: PASS=$PASS WARN=$WARN FAIL=$FAIL --"
[ "$FAIL" -eq 0 ]
