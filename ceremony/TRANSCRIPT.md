# Phase-2 trusted setup transcript: `transact`

The proving key `keys/transact.zkey` is the result of the contributions below, applied in order on top of phase 1.
`bash scripts/verify-ceremony.sh <pot15.ptau>` replays the checks and ends with **ZKey Ok!** and **Ceremony OK**.

Phase 1: the Perpetual Powers of Tau file for 2^15 constraints (`pot15.ptau`, sha256 `4a8eb5a754ed4710d6ad603c2e1a89c72325a448e4474f8694d2c71c7c272f3d`).

Circuit hash: `ff406b4c 91cfd681 8cab11c4 de0c0e1d 271c792b d2760917 dbca154e 9529d6c9 b76dbe6a ea9d1537 5f387b30 be3543c3 33a1cd20 6ebe754d eae208dd 88445a5e`

| # | Contribution | Contribution hash |
| ---: | :--- | :--- |
| 1 | Build machine of the project | `380a860b 98afa5eb 9161a7c6 3283b68f 66509bd6 37acdb05 5d31a6df 360d961d c54f7afa e6a23227 7eac5d5c 7c04e669 739c6d56 c25ca826 d460a12d 504ca443` |
| 2 | Contributor on the owner's machine | `b0a9ffaf 7c1c7f4d 75705e88 87cf6ff5 5191043f b6c3d3e9 f519a19b 34176354 b4b01c40 626798f2 463152b1 392afb6f 70167da0 b1bdd683 c6231c61 c4c48642` |
| 3 | Owner | `c61382e4 c156d10f 1ac11df8 e3098ead e2f30ef5 0d0cdcd4 c50e2fa2 ef60cf68 51bc03f1 cab3603b 9ea80dc2 bed76f5b 185b635d 4325a50f 3fcd0ab3 b357bb64` |
| 4 | Beacon: Robinhood Chain block 124859737 (generator `30aa32d1d3e90382e88e8385ef71b2fcc4ea12e5cea88a89b2718793d094d051`, 2^10 iterations) | `47391617 08ef8c69 7cb4ff38 a1964467 e8d690eb 3bfd8f72 087356a2 0d006bd8 35dcfd6b 5a5d0ab9 566ef700 9743ad05 9fa7e991 0b60449c dcd75f0d 95561f46` |
| 5 | Reviewer team, on an independent machine (2026-11-30) | `297702f0 08ba5875 3884e0f0 e50c2744 654a86bf cafb9445 043abad8 2b780399 d8e6d95e 5b85efa4 56e18334 4526f598 d353b218 85755a3e 30cfb653 46edae6b` |
| 6 | Beacon: Robinhood Chain block 126340621, mined 2026-11-30 07:05:15 UTC (generator `9fbd09015c14ffda2f4c194e3e71286b403f67e96c028f61d719a93be55c97d5`, 2^10 iterations) | `79b3e6c4 ef576aa4 0b1cb933 9d238c1c 71c8b53a a43cc9a9 798417d7 51a9ed03 a25da8c7 a8c7ea9b 4201f269 c3c94dc0 c1446ec9 c00945b6 2330b1d4 83a00dbc` |

Contributions 2 and 3 were made on the same machine, so together they count as one independent source of randomness. Contribution 5
is the only one made on a machine that the project does not control. The setup is safe as long as at least one contributor
discarded their randomness.

Each contributor typed a name when contributing, and the key stores it. `node scripts/check-ceremony.mjs --names` prints them.

## Outputs

| File | sha256 |
| :--- | :--- |
| `keys/transact.zkey` | `57470fe18e9177e20eb6c4b3990d651a37c320c409430fc547854fb0ab090c64` |
| `keys/Groth16Verifier.sol` | `874f858c8d105fb3dfb1f7340cf462acd0c57d9bd1743d253a6a6d586f216502` |
| `keys/vkey.json` | `85b8dad057d8c53c2d26147c2d24263ff8c134fc55427bd14e584de575a2e469` |
| `build/transact.r1cs` (from `scripts/compile.sh`) | `0648d27f814f2aa0d6bacc0619daf8613784ec516c42033d94cd18445f50f15d` |
| `build/transact_js/transact.wasm` (from `scripts/compile.sh`) | `5695e314c0f143a479cad354ef48c20db741eef422b9bfae9b8ce903970e1f65` |

## Where the verifier is deployed

The pool `ShieldedPool` (`0x0D8309714E714CdEe4219aeDe1293F5108Ae406A`) on Robinhood Chain mainnet (4663) uses the
`Groth16Verifier` at `0x0d08FE76e404C8b2F505d75b0cFAB2eb1964067F`, which is the build of `keys/Groth16Verifier.sol`
(see [krypteia-apps/verify](https://github.com/krypteia-apps/verify)).
