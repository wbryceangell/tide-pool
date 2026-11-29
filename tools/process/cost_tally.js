#!/usr/bin/env node
// Cost tally for the pipeline audit: one row per workflow agent, summed from its transcript.
// From the repo root:
//   node tools/process/cost_tally.js            print the rows for every workflow not yet logged
//   node tools/process/cost_tally.js --append   also append them to agents/logs/budget-log.csv
//   node tools/process/cost_tally.js --wf <id>  only that workflow (a prefix of its id is enough)
//
// Transcripts live under ~/.claude/projects/<this repo's path, non-alphanumerics as "-">/<session>/subagents/
// workflows/<wf>/: journal.jsonl names each agent's label, agent-<id>.jsonl is its transcript, and
// agent-<id>.meta.json its type and model. One API message spans several transcript lines that share a message
// id; the last line of each id holds its full usage, so each id counts once and "turns" is the number of ids.
"use strict";
const fs = require("fs");
const os = require("os");
const path = require("path");

// US dollars per million tokens: input, cache read, cache write (5 minute), cache write (1 hour), output.
const RATES = {
	"opus-5.5": [3, 0.3, 3.75, 6, 15],
	"sonnet-5.5": [2, 0.2, 2.5, 4, 10],
	"haiku-5.5": [0.1, 0.01, 0.125, 0.2, 0.5],
};
const HEADER = "date,workflow,agent,label,type,model,effort,turns,input_tokens,cache_read_tokens,cache_write_tokens,output_tokens,total_tokens,cost_usd,started,ended,minutes";
const ROOT = path.resolve(__dirname, "..", "..");
const LOG = path.join(ROOT, "agents", "logs", "budget-log.csv");

const args = process.argv.slice(2);
const append = args.includes("--append");
const wfFilter = args.includes("--wf") ? args[args.indexOf("--wf") + 1] : "";

function rateKey(model) {
	const m = /(opus|sonnet|haiku)-(\d+)-(\d+)/.exec(model || "");
	return m ? `${m[1]}-${m[2]}.${m[3]}` : "";
}
function readJsonl(file) {
	return fs.readFileSync(file, "utf8").split("\n").filter(Boolean).map((l) => {
		try { return JSON.parse(l); } catch { return null; }
	}).filter(Boolean);
}

const slug = ROOT.replace(/[^A-Za-z0-9]/g, "-").toLowerCase();
const projects = path.join(os.homedir(), ".claude", "projects");
const projectDirs = fs.readdirSync(projects).filter((d) => d.toLowerCase() === slug).map((d) => path.join(projects, d));
if (!projectDirs.length) { console.error(`cost_tally: no transcripts for ${ROOT}`); process.exit(1); }

const logged = new Set(fs.existsSync(LOG)
	? fs.readFileSync(LOG, "utf8").split("\n").slice(1).filter(Boolean).map((l) => l.split(",").slice(1, 3).join("|"))
	: []);

const rows = [];
for (const dir of projectDirs) {
	for (const session of fs.readdirSync(dir, { withFileTypes: true }).filter((e) => e.isDirectory())) {
		const wfRoot = path.join(dir, session.name, "subagents", "workflows");
		if (!fs.existsSync(wfRoot)) continue;
		for (const wf of fs.readdirSync(wfRoot)) {
			if (wfFilter && !wf.startsWith(wfFilter)) continue;
			const wfDir = path.join(wfRoot, wf);
			const labels = {};
			const journal = path.join(wfDir, "journal.jsonl");
			if (fs.existsSync(journal)) for (const e of readJsonl(journal)) if (e.type === "started" && e.agentId) labels[e.agentId] = e.label || "";
			for (const f of fs.readdirSync(wfDir).filter((n) => /^agent-.*\.jsonl$/.test(n))) {
				const agentId = f.slice(6, -6);
				if (logged.has(`${wf}|${agentId}`)) continue;
				const metaPath = path.join(wfDir, `agent-${agentId}.meta.json`);
				const meta = fs.existsSync(metaPath) ? JSON.parse(fs.readFileSync(metaPath, "utf8")) : {};
				const byId = new Map();
				let first = "", last = "", effort = "";
				for (const line of readJsonl(path.join(wfDir, f))) {
					if (line.timestamp) { if (!first) first = line.timestamp; last = line.timestamp; }
					if (line.effort && !effort) effort = line.effort;
					const m = line.message;
					if (m && m.id && m.usage) byId.set(m.id, { model: m.model, usage: m.usage });
				}
				let input = 0, read = 0, write5 = 0, write1h = 0, out = 0, model = meta.pickedEffortModel || "";
				for (const { model: mm, usage: u } of byId.values()) {
					model = mm || model;
					input += u.input_tokens || 0;
					read += u.cache_read_input_tokens || 0;
					const cc = u.cache_creation || {};
					const w1 = cc.ephemeral_1h_input_tokens || 0;
					write1h += w1;
					write5 += (u.cache_creation_input_tokens || 0) - w1;
					out += u.output_tokens || 0;
				}
				const r = RATES[rateKey(model)] || [0, 0, 0, 0, 0];
				const cost = (input * r[0] + read * r[1] + write5 * r[2] + write1h * r[3] + out * r[4]) / 1e6;
				const minutes = first && last ? ((Date.parse(last) - Date.parse(first)) / 60000).toFixed(1) : "";
				rows.push([
					(first || "").slice(0, 10), wf, agentId, labels[agentId] || meta.description || "", meta.agentType || "",
					model, effort, byId.size, input, read, write5 + write1h, out, input + read + write5 + write1h + out,
					cost.toFixed(2), first, last, minutes,
				].join(","));
			}
		}
	}
}
rows.sort((a, b) => a.split(",")[14].localeCompare(b.split(",")[14]));
console.log(HEADER);
for (const r of rows) console.log(r);
if (append && rows.length) {
	if (!fs.existsSync(LOG)) fs.writeFileSync(LOG, HEADER + "\n");
	fs.appendFileSync(LOG, rows.join("\n") + "\n");
	console.error(`cost_tally: appended ${rows.length} rows to agents/logs/budget-log.csv`);
}
