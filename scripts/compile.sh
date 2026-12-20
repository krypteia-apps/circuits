#!/usr/bin/env bash
# Compiles the circuit to build/transact.r1cs, build/transact_js/transact.wasm and build/transact.sym.
# Needs circom 2.1.6 or later (the keys were made with the output of circom 2.2.3) and `npm ci` for circomlib.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
circom circuits/transact.circom --r1cs --wasm --sym -o build
sha256sum build/transact.r1cs build/transact_js/transact.wasm
