// Reads the report and the progress of tests/e2e.sh the way another program would.
const assert = require("node:assert");
const { readFileSync } = require("node:fs");

const report = JSON.parse(readFileSync(process.argv[2], "utf8"));
assert.equal(report.format, 1);
assert.deepEqual([report.total, report.current, report.outdated, report.failed], [2, 0, 2, 0]);
assert.deepEqual(report.commands[0].changes.map((c) => [c.kind, c.line]), [["readme", 4], ["printed", null], ["printed", null]]);

const lines = readFileSync(process.argv[3], "utf8").trimEnd().split("\n").map((l) => JSON.parse(l));
assert.deepEqual(lines.map((l) => [l.event, l.done, l.total]), [["started", 0, 2], ["step", 0, 2], ["step", 1, 2], ["finished", 2, 2]]);
