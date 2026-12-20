// Fails unless the Groth16 key has a real multi-party phase-2 setup: at least MIN_CONTRIBUTIONS independent
// contributions followed by a public random beacon. Run before every mainnet deploy:
//   node scripts/check-ceremony.mjs [keys/transact.zkey] [min-contributions, default 3] [--names]
// --names also prints the name each contributor gave, which is stored in the key.
import { readFileSync } from "node:fs";

const args = process.argv.slice(2).filter((a) => a !== "--names");
const showNames = process.argv.includes("--names");
const file = args[0] ?? "keys/transact.zkey";
const MIN = Number(args[1] ?? 3);
const buf = readFileSync(file);
const dv = new DataView(buf.buffer, buf.byteOffset, buf.byteLength);
if (buf.subarray(0, 4).toString() !== "zkey") throw new Error(`${file} is not a zkey file`);
let pos = 8;
const nSections = dv.getUint32(pos, true); pos += 4;
let mpc = null;
for (let i = 0; i < nSections; i++) {
  const type = dv.getUint32(pos, true);
  const size = Number(dv.getBigUint64(pos + 4, true));
  if (type === 10) mpc = pos + 12;
  pos += 12 + size;
}
if (mpc === null) throw new Error("No MPC section (10) in the zkey");

const N8 = 32; // bn128 field element bytes
let p = mpc + 64; // csHash
const n = dv.getUint32(p, true); p += 4;
const list = [];
for (let i = 0; i < n; i++) {
  p += N8 * 2 * 3 + N8 * 4 + 64; // deltaAfter, g1_s, g1_sx (G1), g2_spx (G2), transcript
  const type = dv.getUint32(p, true); p += 4;
  const len = dv.getUint32(p, true); p += 4;
  const end = p + len;
  let name = "";
  while (p < end) {
    const t = buf[p++];
    if (t === 1) { const l = buf[p++]; name = buf.subarray(p, p + l).toString(); p += l; }
    else if (t === 2) p += 1;
    else if (t === 3) { const l = buf[p++]; p += l; }
    else throw new Error("Unknown contribution parameter");
  }
  list.push({ name, beacon: type === 1 });
}

const people = list.filter((c) => !c.beacon);
const lastIsBeacon = list.length > 0 && list[list.length - 1].beacon;
console.log(`${file}: ${people.length} contribution(s)${lastIsBeacon ? " + beacon" : ", no beacon"}`);
list.forEach((c, i) => console.log(`  #${i + 1} ${c.beacon ? "beacon" : "contribution"}${showNames ? ` ${c.name || "(unnamed)"}` : ""}`));
if (people.length < MIN || !lastIsBeacon) {
  console.error(`NOT READY FOR MAINNET: need at least ${MIN} independent contributions followed by a public beacon.`);
  process.exit(1);
}
console.log("Ceremony OK.");
