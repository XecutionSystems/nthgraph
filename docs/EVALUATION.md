# NthGraph scoped evaluation

NthGraph engagements are **scoped per evaluation; pricing is pending** and quoted per scope. This page describes the process and deliverables without plan prices, because there are no self-serve plans to price.

## Process

1. **Scope (written, before work starts).** Vendor watchlist, policy areas (AI/data-use, terms, DPA, subprocessors, security notices), lookback window, and the decision the evaluation must support. Scope is agreed in writing; anything outside it is a separate scope.
2. **Baseline.** Current published policy state for each in-scope vendor, captured with source URLs and retrieval dates.
3. **Delta report.** Dated changes inside the lookback window, each cited to its vendor source, with impact notes and per-record confidence labels. Gaps — vendors or periods that could not be verified — are listed explicitly.
4. **Review.** A walkthrough of the findings, the highest-risk deltas, and recommended questions to put to vendors. Corrections from the review are folded into the final report.

Indicative timeline: scope agreement first, then baseline and report dates are committed in the scope document based on watchlist size. No timeline is promised before scope exists.

## Deliverables

- Cited delta report (the record set behind it follows the `data/schema.json` standard)
- Baseline snapshot references with retrieval dates
- Explicit unverified-gaps list
- Review walkthrough and final corrected report

Ongoing monitoring after an evaluation, if wanted, is scoped separately. An evaluation does not silently become a subscription.

## Data handling

- Evaluation inputs are the vendor names and policy areas you provide, plus published vendor material. NthGraph does not need your customer data, credentials, or internal documents to run an evaluation, and will not ask for them.
- Findings describe published vendor material; your watchlist and report are treated as your confidential business information and are not published.
- The public website's KEV checker runs entirely in the visitor's browser against the official CISA feed; queries are not sent to Xecution.

## What an evaluation is not

Not legal advice, not a compliance certification, not a penetration test, and not a guarantee that a vendor's published policy matches its private practice. It is dated, cited evidence for your vendor-risk decision — with its limits stated.

## Start

Email shane@xecution.org with the vendors you care about and the decision you are making. You will get a written scope (or a straight no if NthGraph is the wrong tool) before any commitment.
