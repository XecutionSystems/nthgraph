# NthGraph methodology

How a vendor change becomes a delta record — and what a record does and does not claim.

## Sources

Records are built only from published vendor material: AI/data-use policies, terms of service, data-processing addenda, subprocessor lists, security/compliance notices, and vendor changelogs. Each record stores the exact public `https` source URL and the date it was retrieved.

Private contract terms, unpublished changes, sales-call statements, and vendor intent are out of scope. If it is not published, it is not a record.

## Record standard

A delta record requires: unique `NG-YYYY-NNN` id, vendor, the date the source states for the change, a type (`ai-policy`, `data-use`, `terms`, `dpa`, `subprocessor`, `security-notice`, `pricing-terms`, `other`), a plain-language summary claiming no more than the source supports, the source URL, the retrieval date, and a confidence label. Schema: `data/schema.json`; enforcement: `tests/validate-data.mjs`.

A record without a citation does not ship. This is a hard gate in CI, not a style preference.

## Confidence labels

- **high** — the vendor source states the change and its date explicitly.
- **medium** — the change is visible in a published revision but the source does not date or describe it explicitly; the summary says what was inferred.
- **low** — partial or ambiguous source. Low-confidence records are labeled and kept visible, never silently upgraded.

## Dates

`date` is the change date as stated by the source. `retrieved_at` is when NthGraph checked the source. If a source gives no change date, the record uses the retrieval date as the observation date, confidence is at most `medium`, and the summary states that the vendor did not date the change.

## Limitations

- Absence of a delta means no change was found in monitored sources — not proof that nothing changed.
- Vendors can revise pages without notice; a cited URL shows current state, and the retrieval date bounds what was verified.
- NthGraph is intelligence for vendor-risk decisions. It is not legal advice, not a compliance certification, and not a substitute for reading the cited source on material decisions.
- The CISA KEV checker reports catalog membership only. Not listed in KEV does not mean safe, patched, or unexploited.

## Corrections

If a record is wrong, it is corrected in the open: the record is amended or removed in a commit that says why. Silent edits to published records are prohibited — the git history is part of the evidence chain.
