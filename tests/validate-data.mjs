// NthGraph data + truth validation. No dependencies; node >= 18.
// Citation standard: a delta without an https source_url does not ship.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
let failures = 0;
const fail = (msg) => {
  failures++;
  console.error("FAIL:", msg);
};
const ok = (msg) => console.log("ok:", msg);

/* ---- deltas.json schema-ish validation ---- */
const deltas = JSON.parse(readFileSync(join(root, "data/deltas.json"), "utf8"));
if (!Array.isArray(deltas)) fail("data/deltas.json must be an array");

const TYPES = new Set([
  "ai-policy", "data-use", "terms", "dpa",
  "subprocessor", "security-notice", "pricing-terms", "other",
]);
const CONFIDENCE = new Set(["high", "medium", "low"]);
const REQUIRED = ["id", "vendor", "date", "type", "title", "summary", "source_url", "retrieved_at", "confidence"];
const seen = new Set();
const isDate = (s) =>
  typeof s === "string" &&
  /^\d{4}-\d{2}-\d{2}$/.test(s) &&
  !Number.isNaN(Date.parse(s + "T00:00:00Z")) &&
  new Date(s + "T00:00:00Z").toISOString().slice(0, 10) === s;

for (const [i, d] of (Array.isArray(deltas) ? deltas : []).entries()) {
  const at = `deltas[${i}] (${d && d.id ? d.id : "no id"})`;
  if (!d || typeof d !== "object") { fail(`${at}: not an object`); continue; }
  for (const key of REQUIRED) {
    if (!(key in d) || d[key] === "" || d[key] == null) fail(`${at}: missing ${key}`);
  }
  for (const key of Object.keys(d)) {
    if (!REQUIRED.includes(key)) fail(`${at}: unexpected field ${key}`);
  }
  if (d.id) {
    if (!/^NG-\d{4}-\d{3,}$/.test(d.id)) fail(`${at}: id must match NG-YYYY-NNN`);
    if (seen.has(d.id)) fail(`${at}: duplicate id`);
    seen.add(d.id);
  }
  if (!isDate(d.date)) fail(`${at}: date must be a valid YYYY-MM-DD date`);
  if (!isDate(d.retrieved_at)) fail(`${at}: retrieved_at must be a valid YYYY-MM-DD date`);
  if (isDate(d.date) && isDate(d.retrieved_at) && d.retrieved_at < d.date) {
    fail(`${at}: retrieved_at precedes date`);
  }
  if (!TYPES.has(d.type)) fail(`${at}: unknown type ${d.type}`);
  if (!CONFIDENCE.has(d.confidence)) fail(`${at}: unknown confidence ${d.confidence}`);
  if (typeof d.source_url !== "string" || !d.source_url.startsWith("https://")) {
    fail(`${at}: source_url is REQUIRED and must be https`);
  } else {
    try { new URL(d.source_url); } catch { fail(`${at}: source_url is not a valid URL`); }
  }
}
ok(`deltas.json: ${Array.isArray(deltas) ? deltas.length : "?"} record(s), citations enforced`);

/* ---- schema.json parses and requires citations ---- */
const schema = JSON.parse(readFileSync(join(root, "data/schema.json"), "utf8"));
const req = schema?.items?.required ?? [];
if (!req.includes("source_url")) fail("data/schema.json must require source_url");
else ok("schema.json requires source_url");

/* ---- truth guards: pricing B, no fake claims (site files only, not tests) ---- */
// Built dynamically so this test file does not itself trip repo-wide greps.
const bannedPricing = [149, 299, 599].map((n) => "$" + n);
bannedPricing.push("/" + "mo", "per " + "month");
const bannedClaims = [
  "ZDR boundary" + ": Verified",
  "Verified 2026 Supply-Chain",
  "DLT-" + "2026",
  "run" + "Scan",
];

// Site files only: repo docs (AGENTS.md etc.) legitimately contain words like
// audit/money; scanning them false-positives on "/mo". Pricing pattern is
// pricing-shaped: $149/mo, 149/mo, $149 per month.
const siteFiles = [
  "index.html", "app.js", "styles.css", "404.html", "llms.txt", "robots.txt",
  "sitemap.xml", "_headers", ".well-known/security.txt",
  "data/deltas.json", "data/schema.json", "README.md",
  "docs/METHODOLOGY.md", "docs/EVALUATION.md",
];
const pricingRe = /\$\s?\d[\d,]*\s*(\/\s?mo\b|per\s+month\b)|\b(149|299|599)\s*\/\s?mo\b/i;

for (const rel of siteFiles) {
  const file = join(root, rel);
  let text;
  try { text = readFileSync(file, "utf8"); } catch { continue; }
  for (const s of bannedPricing) {
    if (text.includes(s)) fail(`${rel}: banned pricing string "${s}" (pricing B: scoped per evaluation)`);
  }
  if (pricingRe.test(text)) fail(`${rel}: banned monthly pricing pattern (pricing B: scoped per evaluation)`);
  for (const s of bannedClaims) {
    if (text.includes(s)) fail(`${rel}: banned fake-claim string "${s}"`);
  }
}
ok("truth guards: no plan pricing, no fake scan/verified claims in site files");

if (failures > 0) {
  console.error(`\nvalidate-data: ${failures} failure(s)`);
  process.exit(1);
}
console.log("\nvalidate-data: PASS");
