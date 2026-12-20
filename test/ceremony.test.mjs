import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, readFileSync } from "node:fs";
import { test } from "node:test";

const sha = (f) => createHash("sha256").update(readFileSync(f)).digest("hex");
const root = new URL("..", import.meta.url).pathname;
const at = (f) => root + f;
const hasZkey = existsSync(at("keys/transact.zkey"));
const needZkey = hasZkey ? {} : { skip: "run npm run fetch-zkey first" };

test("the key files are the ones in the transcript", () => {
  assert.equal(sha(at("keys/Groth16Verifier.sol")), "874f858c8d105fb3dfb1f7340cf462acd0c57d9bd1743d253a6a6d586f216502");
  assert.equal(sha(at("keys/vkey.json")), "85b8dad057d8c53c2d26147c2d24263ff8c134fc55427bd14e584de575a2e469");
});

test("the transcript names the same hashes", () => {
  const t = readFileSync(at("ceremony/TRANSCRIPT.md"), "utf8");
  for (const f of ["keys/Groth16Verifier.sol", "keys/vkey.json"]) assert.ok(t.includes(sha(at(f))), f);
});

test("the proving key matches the transcript", needZkey, () => {
  assert.equal(sha(at("keys/transact.zkey")), "57470fe18e9177e20eb6c4b3990d651a37c320c409430fc547854fb0ab090c64");
});

test("the setup has independent contributions and ends with a public beacon", needZkey, () => {
  const out = execFileSync("node", [at("scripts/check-ceremony.mjs"), at("keys/transact.zkey")], { encoding: "utf8" });
  assert.match(out, /Ceremony OK/);
  assert.match(out, /4 contribution\(s\) \+ beacon/);
});

test("a stricter minimum fails with exit code 1", needZkey, () => {
  const r = spawnSync("node", [at("scripts/check-ceremony.mjs"), at("keys/transact.zkey"), "9"], { encoding: "utf8" });
  assert.equal(r.status, 1);
});

test("a file that is not a zkey is refused", () => {
  const r = spawnSync("node", [at("scripts/check-ceremony.mjs"), at("keys/vkey.json")], { encoding: "utf8" });
  assert.notEqual(r.status, 0);
  assert.match(r.stderr, /not a zkey/);
});

test("the verification key has the seven public inputs of the circuit", () => {
  const vk = JSON.parse(readFileSync(at("keys/vkey.json"), "utf8"));
  assert.equal(vk.nPublic, 7);
  assert.equal(vk.IC.length, 8);
  assert.equal(vk.protocol, "groth16");
  assert.equal(vk.curve, "bn128");
});

test("the circuit compiles to the pinned r1cs and wasm", { skip: spawnSync("circom", ["--version"]).error ? "circom is not installed" : false }, () => {
  execFileSync("bash", [at("scripts/compile.sh")], { cwd: root });
  assert.equal(sha(at("build/transact.r1cs")), "0648d27f814f2aa0d6bacc0619daf8613784ec516c42033d94cd18445f50f15d");
  assert.equal(sha(at("build/transact_js/transact.wasm")), "5695e314c0f143a479cad354ef48c20db741eef422b9bfae9b8ce903970e1f65");
  assert.ok(existsSync(at("build/transact.sym")));
});
