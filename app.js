"use strict";

/* NthGraph delta explorer + CISA KEV checker.
   No fake scans: deltas render from data/deltas.json with citations;
   KEV lookups hit the official CISA feed and report failure honestly. */

const KEV_FEED =
  "https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json";
const KEV_CATALOG =
  "https://www.cisa.gov/known-exploited-vulnerabilities-catalog";

const $ = (id) => document.getElementById(id);

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text != null) node.textContent = text;
  return node;
}

/* ---------- Delta explorer ---------- */

let deltas = [];

function renderDeltas() {
  const list = $("delta-list");
  const status = $("delta-status");
  const query = ($("delta-search").value || "").trim().toLowerCase();
  const type = $("delta-type").value || "";
  list.replaceChildren();

  if (deltas.length === 0) {
    status.textContent =
      "Seed data: no delta records are published in this repository yet. " +
      "Records ship only with a cited source URL — see README for the seed process. " +
      "An empty list is the honest state, not a placeholder dataset.";
    return;
  }

  const visible = deltas.filter((d) => {
    if (type && d.type !== type) return false;
    if (!query) return true;
    return [d.vendor, d.title, d.summary, d.type]
      .join(" ")
      .toLowerCase()
      .includes(query);
  });

  status.textContent =
    visible.length + " of " + deltas.length + " cited delta record(s).";

  if (visible.length === 0) {
    list.append(el("div", "empty", "No records match the current filters."));
    return;
  }

  for (const d of visible) {
    const card = el("article", "delta");
    const meta = el("p", "delta-meta");
    meta.append(
      el("span", "tag", d.type),
      document.createTextNode(
        " " + d.vendor + " · " + d.date + " · confidence: " + d.confidence
      )
    );
    card.append(meta, el("h3", null, d.title), el("p", null, d.summary));
    const cite = el("p", "note");
    const link = el("a", null, "Source");
    link.href = d.source_url;
    link.rel = "noopener";
    cite.append(
      link,
      document.createTextNode(" · retrieved " + d.retrieved_at + " · " + d.id)
    );
    card.append(cite);
    list.append(card);
  }
}

async function loadDeltas() {
  const status = $("delta-status");
  try {
    const res = await fetch("data/deltas.json", { cache: "no-cache" });
    if (!res.ok) throw new Error("HTTP " + res.status);
    const data = await res.json();
    if (!Array.isArray(data)) throw new Error("deltas.json is not an array");
    deltas = data
      .slice()
      .sort((a, b) => String(b.date).localeCompare(String(a.date)));
    const types = [...new Set(deltas.map((d) => d.type))].sort();
    const select = $("delta-type");
    for (const t of types) {
      const opt = el("option", null, t);
      opt.value = t;
      select.append(opt);
    }
    if (deltas.length > 0) $("delta-filters").hidden = false;
    renderDeltas();
  } catch (err) {
    status.textContent =
      "Delta data could not be loaded (" + err.message + "). " +
      "No records are shown rather than showing unverified ones.";
  }
}

/* ---------- CISA KEV checker ---------- */

let kevCache = null;

async function loadKev() {
  if (kevCache) return kevCache;
  const res = await fetch(KEV_FEED, { cache: "default" });
  if (!res.ok) throw new Error("CISA feed returned HTTP " + res.status);
  const data = await res.json();
  if (!data || !Array.isArray(data.vulnerabilities)) {
    throw new Error("CISA feed format not recognized");
  }
  kevCache = data;
  return data;
}

function kevMessage(className, heading, body) {
  const box = el("div", "result " + className);
  box.append(el("h3", null, heading), el("p", null, body));
  return box;
}

async function checkKev(event) {
  event.preventDefault();
  const input = $("kev-input");
  const result = $("kev-result");
  const cve = input.value.trim().toUpperCase();
  result.replaceChildren();

  if (!/^CVE-\d{4}-\d{4,}$/.test(cve)) {
    result.append(
      kevMessage(
        "result-error",
        "Invalid CVE format",
        "Enter a CVE ID like CVE-2024-12345. No lookup was performed."
      )
    );
    return;
  }

  result.append(el("p", "note", "Checking the official CISA KEV catalog…"));
  try {
    const catalog = await loadKev();
    const hit = catalog.vulnerabilities.find(
      (v) => String(v.cveID).toUpperCase() === cve
    );
    result.replaceChildren();
    if (hit) {
      const box = kevMessage(
        "result-found",
        cve + " is listed in CISA KEV",
        [
          hit.vendorProject,
          hit.product,
          hit.vulnerabilityName,
        ]
          .filter(Boolean)
          .join(" — ")
      );
      const facts = el("p", "note");
      facts.textContent =
        "Date added: " + (hit.dateAdded || "not stated") +
        " · Federal due date: " + (hit.dueDate || "not stated") +
        " · Known ransomware use: " +
        (hit.knownRansomwareCampaignUse || "not stated") +
        ". Catalog version: " + (catalog.catalogVersion || "not stated") + ".";
      const more = el("p", null);
      const link = el("a", null, "View in the CISA KEV catalog");
      link.href = KEV_CATALOG;
      link.rel = "noopener";
      more.append(link);
      box.append(facts, more);
      if (hit.shortDescription) box.append(el("p", null, hit.shortDescription));
      if (hit.requiredAction) {
        box.append(el("p", null, "Required action (federal): " + hit.requiredAction));
      }
      result.append(box);
    } else {
      result.append(
        kevMessage(
          "result-clear",
          cve + " was not found in the CISA KEV catalog",
          "That means CISA has not listed it as known-exploited as of catalog version " +
            (catalog.catalogVersion || "unknown") +
            ". It does not mean the vulnerability is safe, patched, or unexploited."
        )
      );
    }
  } catch (err) {
    result.replaceChildren(
      kevMessage(
        "result-error",
        "Lookup failed — no result",
        "The CISA KEV feed could not be loaded from your browser (" +
          err.message +
          "). This can happen with network or cross-origin restrictions. " +
          "No conclusion about " + cve + " can be drawn from this page right now."
      )
    );
    const more = el("p", null);
    const link = el("a", null, "Check directly in the CISA KEV catalog");
    link.href = KEV_CATALOG;
    link.rel = "noopener";
    more.append(link);
    result.append(more);
  }
}

document.addEventListener("DOMContentLoaded", () => {
  loadDeltas();
  $("delta-search").addEventListener("input", renderDeltas);
  $("delta-type").addEventListener("change", renderDeltas);
  $("kev-form").addEventListener("submit", checkKev);
});
