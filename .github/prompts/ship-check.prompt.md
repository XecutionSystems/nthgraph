---
mode: agent
description: Pre-ship gate — build, test, doctor, phone-width, rollback, blast radius
tools: ['codebase', 'search', 'problems', 'terminal']
---

Read `AGENTS.md` first. Run the ship gate on the current branch; do not deploy anything.

1. Diff summary: files changed, blast radius, who/what is affected, rollback command (exact).
2. Run: `bash scripts/xecution-doctor.sh .`, the project's test command, typecheck/lint if configured, `wrangler deploy --dry-run` if this is a Worker. Report real output, not assumptions.
3. Phone-width check (390px) for any UI change: overflow, tap targets, CTA hierarchy. Deployed-and-rendering is not working.
4. Secrets/config: no values in diff, new env names documented, `.env.example` updated with names only.
5. Evidence grade per claim (E0-E5). Name what is NOT verified.
6. Verdict: READY FOR SHANE GO / NOT READY (exact blockers). Production deploy is Shane's gate — stage the exact command, never fire it.
