// NthGraph smoke checks: files exist, security headers, pricing-B copy, CTA.
import { existsSync, readFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
let failures = 0;
const fail = (msg) => { failures++; console.error("FAIL:", msg); };
const ok = (msg) => console.log("ok:", msg);
const read = (rel) => readFileSync(join(root, rel), "utf8");

const requiredFiles = [
  "index.html", "app.js", "styles.css", "404.html",
  "data/deltas.json", "data/schema.json",
  "_headers", ".well-known/security.txt", "llms.txt", "robots.txt", "sitemap.xml",
  ".github/workflows/ci.yml", "README.md",
  "docs/METHODOLOGY.md", "docs/EVALUATION.md",
];
for (const f of requiredFiles) {
  if (!existsSync(join(root, f))) fail(`missing file: ${f}`);
}
ok(`required files present (${requiredFiles.length})`);

const headers = read("_headers");
for (const needle of [
  "Content-Security-Policy",
  "connect-src",
  "https://www.cisa.gov",
  "frame-ancestors 'none'",
  "X-Content-Type-Options: nosniff",
  "Referrer-Policy",
  "Permissions-Policy",
]) {
  if (!headers.includes(needle)) fail(`_headers missing: ${needle}`);
}
ok("_headers: CSP + hardening present");

const security = read(".well-known/security.txt");
if (!security.includes("Contact: mailto:shane@xecution.org")) fail("security.txt contact missing");
if (!/Expires: 2027-12-31/.test(security)) fail("security.txt expiry missing");
ok("security.txt contact + expiry");

const index = read("index.html");
if (!index.includes("scoped per evaluation")) fail("index.html missing pricing-B copy");
if (!index.includes("pricing is pending") && !index.includes("pricing pending")) {
  fail("index.html missing pricing-pending copy");
}
if (!index.includes("mailto:shane@xecution.org?subject=NthGraph")) fail("index.html mailto CTA missing");
if (/<script(?![^>]*\bsrc=)[^>]*>/.test(index.replace(/<script type="application\/ld\+json">[\s\S]*?<\/script>/, ""))) {
  fail("index.html contains inline script (CSP: external app.js only)");
}
if (!index.includes('src="app.js"')) fail("index.html must load external app.js");
if (!index.includes("205 Casa St, San Luis Obispo, CA 93405")) fail("index.html footer address missing");
ok("index.html: pricing B, mailto CTA, CSP-compatible, footer");

const app = read("app.js");
if (!app.includes("known_exploited_vulnerabilities.json")) fail("app.js must use official CISA KEV feed");
if (!app.includes("Lookup failed")) fail("app.js must report KEV lookup failure honestly");
ok("app.js: real KEV feed + honest failure state");

const llms = read("llms.txt");
if (!llms.includes("scoped per evaluation")) fail("llms.txt missing pricing-B truth");
ok("llms.txt truthful pricing B");

const ci = read(".github/workflows/ci.yml");
if (!ci.includes("contents: read")) fail("ci.yml must use least-privilege permissions");
if (!ci.includes("validate-data.mjs") || !ci.includes("smoke.mjs")) fail("ci.yml must run both test suites");
ok("ci.yml least-privilege + tests wired");

if (failures > 0) {
  console.error(`\nsmoke: ${failures} failure(s)`);
  process.exit(1);
}
console.log("\nsmoke: PASS");
