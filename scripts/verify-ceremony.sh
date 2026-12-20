#!/usr/bin/env bash
# Checks the whole chain from the circuit to the keys:
#   1. the circuit compiles to the r1cs and wasm that the transcript names
#   2. the proving key is a valid phase-2 key for that r1cs on top of the phase-1 file
#   3. the verification key and the Solidity verifier are what that proving key exports
#   4. the setup has enough independent contributions and ends with a public beacon
# Usage: bash scripts/verify-ceremony.sh path/to/pot15.ptau
set -euo pipefail
cd "$(dirname "$0")/.."
PTAU="${1:?usage: verify-ceremony.sh path/to/pot15.ptau}"
SNARKJS="node node_modules/snarkjs/build/cli.cjs"

echo "phase-1 file: $(sha256sum "$PTAU" | cut -d' ' -f1)  (expected 4a8eb5a754ed4710d6ad603c2e1a89c72325a448e4474f8694d2c71c7c272f3d)"
bash scripts/compile.sh
$SNARKJS zkey verify build/transact.r1cs "$PTAU" keys/transact.zkey

$SNARKJS zkey export verificationkey keys/transact.zkey build/vkey.json
cmp <(node -e 'console.log(JSON.stringify(JSON.parse(require("fs").readFileSync("build/vkey.json"))))') \
    <(node -e 'console.log(JSON.stringify(JSON.parse(require("fs").readFileSync("keys/vkey.json"))))') && echo "vkey.json is the key that keys/transact.zkey exports"
$SNARKJS zkey export solidityverifier keys/transact.zkey build/Groth16Verifier.sol
cmp build/Groth16Verifier.sol keys/Groth16Verifier.sol && echo "Groth16Verifier.sol is the verifier that keys/transact.zkey exports"

node scripts/check-ceremony.mjs keys/transact.zkey
