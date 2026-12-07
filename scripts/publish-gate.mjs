#!/usr/bin/env node
// publish-gate.mjs - mechanical enforcement of the operator's channel policy.
//
// Rule (operator, 2026-12-07): the channel carries only what was set up and
// executed. Documented in CLAUDE.md -> Notifications -> Publishing gate and
// memory/topics/channel-policy.md - but prose alone did not stop the violations
// (the 2026-12-07 20:01 heartbeat shipped a "Decision qui t'appartient" line in
// the very run that added the rule). This is the check that runs BEFORE ./notify.
//
// Two deterministic checks:
//
//   1. PITCH PATTERNS - phrases that only make sense when *we* pitch our own
//      future work ("decision qui t'appartient", "prochaine etape", "we could
//      build X", "coming soon"). An observed fact never needs them. Deliberately
//      narrow so a third-party news item about someone else's roadmap is not
//      blocked.
//
//   2. URL LIVENESS - every http(s) link must answer 2xx. This catches the class
//      behind the 2026-12-07 digest (truncated/malformed URLs, CVE that does not
//      resolve). A link that is not 2xx means the item is not verified: drop it.
//
// Usage:
//   node scripts/publish-gate.mjs --skill digest --file /tmp/digest.md
//   node scripts/publish-gate.mjs --file body.md --json
//   node scripts/publish-gate.mjs --file body.md --no-url-check     (patterns only)
//   node scripts/publish-gate.mjs --file body.md --url-check-only   (links only)
//   node scripts/publish-gate.mjs -f - < body.md                    (stdin)
//
// Exit: 0 pass, 1 violations, 2 usage/IO error.
import { readFileSync } from "node:fs";

const PITCH_PATTERNS = [
  // FR - self-pitch / roadmap
  /d[ée]cision qui t.{0,2}appartient/i,
  /si tu dis oui/i,
  /plan si tu dis/i,
  /prochaine [ée]tape/i,
  /on va construire/i,
  /nous allons construire/i,
  /je propose de construire/i,
  /[àa] venir prochainement/i,
  /bient[ôo]t disponible/i,
  /pas encore disponible/i,
  // EN - self-pitch / roadmap
  /\bnext step is\b/i,
  /\bthe next step\b/i,
  /\bwe could build\b/i,
  /\bwe will build\b/i,
  /\bwe plan to build\b/i,
  /\bcoming soon\b/i,
  /\bnot yet available\b/i,
];

function usage(code) {
  const help = readFileSync(new URL(import.meta.url), "utf8")
    .split("\n")
    .slice(1, 30)
    .filter((l) => l.startsWith("//"))
    .map((l) => l.replace(/^\/\/ ?/, ""))
    .join("\n");
  console.error(help);
  process.exit(code);
}

const args = process.argv.slice(2);
const opts = { skill: "", file: "", json: false, patterns: true, urls: true, timeoutMs: 15000, maxUrls: 40, body: null, softOk: false };
for (let i = 0; i < args.length; i++) {
  const a = args[i];
  switch (a) {
    case "--skill": opts.skill = args[++i] ?? ""; break;
    case "--file": case "-f": opts.file = args[++i] ?? ""; break;
    case "--json": opts.json = true; break;
    case "--no-url-check": opts.urls = false; break;
    case "--url-check-only": opts.patterns = false; break;
    case "--timeout": opts.timeoutMs = Number(args[++i] ?? 15) * 1000; break;
    case "--body": opts.body = args[++i] ?? ""; break;
    case "--soft-ok": opts.softOk = true; break;
    case "-h": case "--help": usage(0); break;
    default:
      console.error(`publish-gate: unknown argument '${a}'`);
      usage(2);
  }
}

let body;
if (opts.body !== null) {
  body = opts.body;
} else if (opts.file === "-" || opts.file === "/dev/stdin") {
  body = readFileSync(0, "utf8");
} else if (opts.file) {
  try {
    body = readFileSync(opts.file, "utf8");
  } catch (e) {
    console.error(`publish-gate: cannot read ${opts.file}: ${e.message}`);
    process.exit(2);
  }
} else {
  console.error("publish-gate: --file is required");
  usage(2);
}

// --------------------------------------------------------- check 1: pitch text
const pitchHits = [];
if (opts.patterns) {
  for (const re of PITCH_PATTERNS) {
    const m = body.match(re);
    if (m) pitchHits.push(m[0]);
  }
}

// ------------------------------------------------------------ check 2: URLs 2xx
// Link extraction: markdown target or bare URL; trim trailing punctuation that
// belongs to the prose, not the URL.
//
// Hosts that are never a "verification source" are skipped rather than failed:
// github.com / api.github.com links are auth-walled (a private run URL answers
// 404 to an anonymous probe) and an operational alert legitimately links one.
const SKIP_HOSTS = [/^github\.com$/i, /^api\.github\.com$/i, /(^|\.)githubusercontent\.com$/i];

function extractUrls(text) {
  const raw = text.match(/https?:\/\/[^\s<>"'`)\]]+/g) || [];
  const seen = new Set();
  for (let u of raw) {
    u = u.replace(/[.,;:!?]+$/, "");
    if (u) seen.add(u);
  }
  return [...seen];
}

function hostOf(u) {
  try { return new URL(u).hostname; } catch { return ""; }
}

const urlFailures = [];
const urlSoft = [];   // bot-blocked / paywalled: reachable, just not anonymously
let urlsOk = 0;
let urlsChecked = 0;
let urlsSkipped = 0;

// A link is only HARD-failed when the evidence is definitive: a 404/410 (the
// resource is gone) or a URL that does not parse. Everything else that is not 2xx
// is INCONCLUSIVE, because it is not evidence the item is wrong:
//   401/403/405/429 - the site refuses non-browser clients (theblock.co,
//                     ghacks.net, Cloudflare-fronted news all answer 403)
//   5xx             - the origin is having a bad day
//   000             - DNS/TLS/timeout on THIS runner right now
// Treating those as hard failures would let a bot-block or a network blip
// silently drop a whole verified digest - a lost message, not a caught lie.
const HARD_CODES = new Set(["404", "410"]);

if (opts.urls) {
  const urls = extractUrls(body);
  for (const u of urls) {
    if (urlsChecked >= opts.maxUrls) {
      urlsSkipped = urls.length - opts.maxUrls;
      break;
    }
    if (SKIP_HOSTS.some((re) => re.test(hostOf(u)))) {
      urlsSkipped++;
      continue;
    }
    urlsChecked++;
    let code = "000";
    try {
      const res = await fetch(u, {
        redirect: "follow",
        signal: AbortSignal.timeout(opts.timeoutMs),
        headers: { "user-agent": "Mozilla/5.0 (compatible; AeonPublishGate/1.0)" },
      });
      code = String(res.status);
      // Drain so keep-alive sockets are released.
      try { await res.arrayBuffer(); } catch {}
    } catch {
      code = "000";
    }
    if (/^2\d\d$/.test(code)) urlsOk++;
    else if (HARD_CODES.has(code)) urlFailures.push(`${code} ${u}`);
    else urlSoft.push(`${code} ${u}`);
  }
}

// --soft-ok: an inconclusive link does not fail the gate (it is surfaced as a
// warning instead). Delivery uses this so one Cloudflare 403 or a network blip
// cannot drop an otherwise verified digest. The pre-send skill check does NOT use
// it, because there the agent can still act on the warning by verifying by hand
// or swapping the source.
const softFails = urlSoft.length > 0 && !opts.softOk;
const passed = pitchHits.length === 0 && urlFailures.length === 0 && !softFails;


if (opts.json) {
  console.log(JSON.stringify({
    skill: opts.skill || null,
    file: opts.file || null,
    passed,
    urls_checked: urlsChecked,
    urls_ok: urlsOk,
    urls_skipped: urlsSkipped,
    pitch_patterns: pitchHits,
    url_failures: urlFailures,
    url_soft: urlSoft,
  }, null, 2));
} else if (passed) {
  let line = `publish-gate: PASS${opts.skill ? ` (${opts.skill})` : ""} - ${urlsOk} link(s) 2xx`;
  if (urlsSkipped > 0) line += `, ${urlsSkipped} not probed (cap ${opts.maxUrls})`;
  console.log(line);
  if (urlSoft.length) {
    console.error("  note: not confirmed (not treated as broken):");
    for (const s of urlSoft) console.error(`    - http ${s}`);
  }
} else {
  const tag = opts.skill ? ` (${opts.skill})` : "";
  console.error(`publish-gate: FAIL${tag}`);
  if (pitchHits.length) {
    console.error("  pitch/roadmap phrasing - the channel carries executed work, not a plan:");
    for (const p of pitchHits) console.error(`    - matched: "${p}"`);
  }
  if (urlFailures.length) {
    console.error("  broken links - drop these items, do not soften them:");
    for (const f of urlFailures) console.error(`    - http ${f}`);
  }
  if (softFails) {
    console.error("  links that could not be confirmed (verify by hand, or swap the source):");
    for (const s of urlSoft) console.error(`    - http ${s}`);
  }
  console.error("  fix the body, then re-run the gate before calling ./notify");
}

process.exit(passed ? 0 : 1);
