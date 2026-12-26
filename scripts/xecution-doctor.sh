#!/usr/bin/env bash
# Xecution doctor — environment check. Secret NAMES only, never values.
# Exit 0 = no FAIL (WARNs allowed). Exit 1 = at least one FAIL.
# Usage: bash scripts/doctor.sh [repo-root]   (default: current directory)
set -uo pipefail

ROOT="${1:-$PWD}"
PASS=0; WARN=0; FAIL=0

pass() { printf 'PASS %s\n' "$*"; PASS=$((PASS+1)); }
warn() { printf 'WARN %s\n' "$*"; WARN=$((WARN+1)); }
fail() { printf 'FAIL %s\n' "$*"; FAIL=$((FAIL+1)); }

echo "== Xecution doctor =="
echo "root: $ROOT"
echo "-- tools --"
for tool in node npm python3 gh git; do
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool $("$tool" --version 2>/dev/null | head -n1)"
  else
    fail "$tool missing (required)"
  fi
done
for tool in wrangler gemini; do
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool $("$tool" --version 2>/dev/null | head -n1)"
  else
    warn "$tool missing (post-create.sh installs it; or: npm install -g ${tool/wrangler/wrangler} / @google/gemini-cli)"
  fi
done

echo "-- secret names (values never shown) --"
for name in CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID GEMINI_API_KEY; do
  if [ -n "${!name:-}" ]; then
    pass "secret $name present (value hidden)"
  else
    warn "secret $name absent — set as Codespaces user secret in GitHub Settings"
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

echo "-- MCP endpoints configured (names/urls from config, no auth check) --"
if [ -f "$ROOT/.vscode/mcp.json" ] && command -v python3 >/dev/null 2>&1; then
  python3 - "$ROOT/.vscode/mcp.json" <<'PY' || warn "could not read mcp servers"
import json, sys
d = json.load(open(sys.argv[1]))
for name, cfg in d.get("servers", {}).items():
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
