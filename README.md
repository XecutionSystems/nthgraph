# NthGraph

Vendor AI-policy delta intelligence by [Xecution](https://xecution.org/). NthGraph tracks dated vendor AI-policy, terms, data-processing, and subprocessor changes as cited delta records, so security and compliance teams can see what changed, when, and where it was published.

**Pricing: scoped per evaluation; pricing pending.** Engagements are quoted per scope after the vendor watchlist is agreed. No self-serve subscription plan is offered at this time — do not quote plan prices for NthGraph.

## Source of truth

This repository is the source of truth for NthGraph going forward. If a live surface disagrees with this repo, the disagreement is a defect to reconcile, not a second truth. The previous demo page (a scan that scanned nothing and unsourced advisories) is replaced by this tree: real data files, a real CISA KEV lookup, tests, and CI.

Visual design in this tree is **preview-pending owner review** (Gemini designs visuals; Shane gives the preview verdict). Nothing here claims to match the current live nth.xecution.org appearance, and no live swap happens without Shane's explicit go.

## Data citation standard (exceed-minimum)

Every delta record in `data/deltas.json` must carry:

- `id` (`NG-YYYY-NNN`, unique), `vendor`, `date`, `type`, `title`, `summary`
- `source_url` — **required, https, public vendor source**
- `retrieved_at` — date the source was checked
- `confidence` — `high` / `medium` / `low`, labeled honestly

A delta without a citation does not ship. `tests/validate-data.mjs` enforces the schema (`data/schema.json`), citation presence, valid dates, and unique ids, and guards against plan-pricing copy and fake verified claims re-entering the site files.

### Seed process

`data/deltas.json` currently ships as an **empty array** — deliberately. Seed records are added only from sources verified at seed time:

1. Pick a vendor change from a public vendor page (policy, changelog, subprocessor list, security notice).
2. Record the date the source itself states; if the source states no date, confidence is at most `medium` and the summary says so.
3. Paste the exact source URL, set `retrieved_at` to the check date, write a summary that claims no more than the source supports.
4. Run `node tests/validate-data.mjs && node tests/smoke.mjs`.
5. Open a PR; citation spot-check is part of review.

The historical live delta set must be exported and citation-backfilled before import — uncited historical rows do not enter this repo as facts.

## What's in the tree

| Path | Purpose |
|---|---|
| `index.html` / `styles.css` / `app.js` | Product page, delta explorer, CISA KEV checker (CSP-compatible, no inline scripts) |
| `data/deltas.json` / `data/schema.json` | Cited delta records + JSON Schema |
| `tests/` | Zero-dependency Node validation + smoke checks |
| `_headers` | Cloudflare Pages security headers (CSP allows only self + cisa.gov) |
| `.well-known/security.txt`, `llms.txt`, `robots.txt`, `sitemap.xml`, `404.html` | Trust/discovery surfaces |
| `.github/workflows/ci.yml` | Tests, JSON validation, secret-scan grep, HTML sanity (least-privilege) |
| `docs/METHODOLOGY.md`, `docs/EVALUATION.md` | How records are made; how a scoped evaluation runs |

Dev-cockpit files (`.devcontainer/`, `.vscode/`, `AGENTS.md`, etc.) already live in this repo and are not duplicated here.

## Local development

```bash
node tests/validate-data.mjs
node tests/smoke.mjs
python3 -m http.server 8787        # or: npx wrangler pages dev .
# open http://localhost:8787
```

The KEV checker fetches the official CISA feed from the browser; if the feed is unreachable it reports the failure and links to the CISA catalog instead of guessing.

## Deploy gate

No deploy, DNS change, or live-surface swap without Shane's preview verdict and explicit go. Pricing copy changes require the same gate — pricing B (scoped per evaluation, pricing pending) was locked Dec 25, 2026.

## Contact

Evaluation requests: shane@xecution.org (Corey CC'd on Xecution sales mail). Security: see `.well-known/security.txt`.

## Kill criteria

NthGraph is reviewed against traction by **Feb 12, 2027**: if scoped evaluations have not produced paying customers by then, the product is killed or folded rather than carried. Enterprise polish serves first collected cash, not the reverse.
