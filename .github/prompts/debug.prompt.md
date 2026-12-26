---
mode: agent
description: Root-cause debugging — reproduce, isolate, fix surgically, prove it
tools: ['codebase', 'search', 'problems', 'terminal']
---

Read `AGENTS.md` first. Debug the failure I describe (or the failing test/error in context):

1. Reproduce first with the smallest command; capture exact error output. No fix before reproduction.
2. Isolate: exact location -> root cause -> blast radius. Check recent diffs, config/env drift, and dependency changes before blaming logic.
3. Two-strike rule: never retry a failing command identically; mutate inputs, then switch mechanism.
4. Fix surgically — smallest diff that kills the root cause, no vanity rewrites, no gutting working logic.
5. Prove: re-run the reproduction (now passing) + the relevant test suite. Report output verbatim.
6. If you cannot reproduce, say so plainly and name the exact evidence needed. Never fabricate a cause.
