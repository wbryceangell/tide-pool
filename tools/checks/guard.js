#!/usr/bin/env node
// Folder guard: fails a card branch that writes outside its card's folders, or deletes its card file.
// Usage: node tools/checks/guard.js card/<id> [base]   (base defaults to main)
"use strict";
const { execSync } = require("child_process");
const fs = require("fs");
const path = require("path");

const branch = process.argv[2];
const base = process.argv[3] || "main";
if (!branch || !branch.startsWith("card/")) {
	console.log("guard: usage: node tools/checks/guard.js card/<id> [base]");
	process.exit(2);
}
const id = branch.slice("card/".length);
const git = (cmd) => execSync(`git ${cmd}`, { encoding: "utf8" }).trim();

const cardsDir = path.join("agents", "cards");
const cardFile = fs.readdirSync(cardsDir).find((f) => f.startsWith(id + "-"));
if (!cardFile) {
	console.log(`guard: FAIL no card file for ${id} in agents/cards/`);
	process.exit(1);
}
const card = fs.readFileSync(path.join(cardsDir, cardFile), "utf8");
const m = card.match(/folders:\s*([^\n]+)/);
if (!m) {
	console.log(`guard: FAIL ${cardFile} has no folders: line`);
	process.exit(1);
}
const folders = m[1].split(/[,\s]+/).filter(Boolean).map((f) => f.replace(/^\.\//, ""));

const changed = git(`diff --name-status ${base}...${branch}`).split("\n").filter(Boolean);
const bad = [];
for (const line of changed) {
	const [status, file] = line.split(/\t/);
	if (file === `agents/cards/${cardFile}` && status === "D") bad.push(`${file} (card file deleted)`);
	else if (!folders.some((f) => file === f || file.startsWith(f.endsWith("/") ? f : f + "/"))) bad.push(file);
}
if (bad.length) {
	console.log(`guard: FAIL ${branch} writes outside ${folders.join(", ")}:`);
	for (const b of bad) console.log("  " + b);
	process.exit(1);
}
console.log(`guard: ok (${changed.length} files in ${folders.join(", ")})`);
