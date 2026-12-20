# Krypteia circuits

The zero-knowledge circuit behind [Krypteia](https://krypteia.vercel.app), its Groth16 keys and the record of the trusted setup.
The `ShieldedPool` contract on Robinhood Chain accepts a spend only when a proof of this circuit verifies.

## The circuit

`circuits/transact.circom` (Circom 2.1.6, 20 tree levels) spends one note and re-shields the change.

| Public input | Meaning |
| :--- | :--- |
| `root` | A recent root of the pool's Merkle tree |
| `aspRoot` | A recent root of the association set |
| `nullifierHash` | `Poseidon(nullifier)`, which marks the note as spent |
| `outCommitment` | The commitment of the change note |
| `asset` | The asset address of the note (`0` for ETH) |
| `publicAmount` | The amount that leaves the note: fees, the withdrawal or the swap input |
| `extDataHash` | Hash of the recipient, relayer, fee and swap limits, which binds them to the proof |

| Private input | Meaning |
| :--- | :--- |
| `nullifier`, `secret`, `amount` | The note: `Poseidon(Poseidon(nullifier, secret), asset, amount)` |
| `pathElements`, `pathIndices` | The Merkle path of the note in the pool tree |
| `aspPathElements`, `aspPathIndices` | The Merkle path of the same note in the association set |
| `outNullifier`, `outSecret`, `outAmount` | The change note |

The circuit checks that:

- the note is a leaf of the pool tree under `root` and a leaf of the association set under `aspRoot`;
- `nullifierHash` is the hash of the note's nullifier;
- `amount = outAmount + publicAmount`, with each of the three values below 2^248, so nothing wraps around the field;
- the change note has the same asset and hashes to `outCommitment`;
- `extDataHash` is used in a constraint, so the proof cannot be reused with other recipient, relayer or fee values.

## Files

| Path | Contents |
| :--- | :--- |
| `circuits/transact.circom` | The circuit |
| `keys/transact.zkey` | The final proving key (10.9 MB). Not stored here: `npm run fetch-zkey` downloads the same file the app loads in the browser and checks its sha256 |
| `keys/vkey.json` | The verification key |
| `keys/Groth16Verifier.sol` | The Solidity verifier exported from the proving key, deployed on mainnet |
| `ceremony/TRANSCRIPT.md` | The contributions, their hashes and the sha256 of every output |
| `scripts/fetch-zkey.sh` | Downloads the proving key from the site and checks it against the transcript |
| `scripts/compile.sh` | Compiles the circuit with `circom` |
| `scripts/verify-ceremony.sh` | Checks the circuit, the proving key, the verification key and the verifier against each other |
| `scripts/check-ceremony.mjs` | Reads the contributions stored in the proving key |

## Trusted setup

Groth16 needs a setup. This one has a phase 1 from the Perpetual Powers of Tau, and a phase 2 with three contributions from the
project and one from an independent reviewer machine, with two public beacons taken from Robinhood Chain block hashes. The proving
key is safe as long as one contributor discarded their randomness. See [ceremony/TRANSCRIPT.md](ceremony/TRANSCRIPT.md).

## Verify it yourself

You need Node 20 or later, [circom](https://docs.circom.io) 2.1.6 or later, and the phase-1 file `pot15.ptau` (sha256
`4a8eb5a754ed4710d6ad603c2e1a89c72325a448e4474f8694d2c71c7c272f3d`, not stored here because of its size).

```bash
npm ci
npm run fetch-zkey                               # the proving key, checked against the transcript
npm test                                         # hashes, key shape, contribution check, and the compile when circom is installed
bash scripts/verify-ceremony.sh path/to/pot15.ptau
```

`verify-ceremony.sh` compiles the circuit and prints the sha256 of the r1cs and the wasm, runs `snarkjs zkey verify` (**ZKey Ok!**),
exports the verification key and the Solidity verifier from the proving key and compares them with the files here, and runs the
contribution check (**Ceremony OK**). The deployed verifier is checked against `keys/Groth16Verifier.sol` in
[krypteia-apps/verify](https://github.com/krypteia-apps/verify).

## Third-party code

The circuit includes templates from `circomlib` 2.0.5 (Poseidon, bit conversion, comparators), which is licensed under GPL-3.0. It is
installed from npm and not copied into this repository.

## Related

| Repository | What it holds |
| :--- | :--- |
| [contracts](https://github.com/krypteia-apps/contracts) | The pool and the verifier contract |
| [verify](https://github.com/krypteia-apps/verify) | Checks the deployed contracts against the source |
| [docs](https://github.com/krypteia-apps/docs) | How notes, proofs and association sets work |

## License

[MIT](LICENSE)
