#!/usr/bin/env bash
# Downloads the final proving key from the Krypteia site (the same file the app loads in the browser)
# and checks its sha256 against ceremony/TRANSCRIPT.md.
set -euo pipefail
cd "$(dirname "$0")/.."
URL="${ZKEY_URL:-https://krypteia.vercel.app/zk/transact.zkey}"
WANT=57470fe18e9177e20eb6c4b3990d651a37c320c409430fc547854fb0ab090c64
curl -fsSL "$URL" -o keys/transact.zkey
GOT=$(sha256sum keys/transact.zkey | cut -d' ' -f1)
[ "$GOT" = "$WANT" ] || { echo "sha256 mismatch: $GOT" >&2; rm -f keys/transact.zkey; exit 1; }
echo "keys/transact.zkey downloaded, sha256 matches the transcript"
